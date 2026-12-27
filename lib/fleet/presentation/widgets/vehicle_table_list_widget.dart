import 'package:flutter/material.dart';
import '../../domain/model/vehicle.dart';
import '../../domain/model/vehicle_status.dart';

class VehicleTableListWidget extends StatefulWidget {
  final List<Vehicle> vehicles;
  final void Function(Vehicle)? onView;
  final void Function(Vehicle)? onEdit;
  final void Function(Vehicle)? onDelete;

  const VehicleTableListWidget({
    super.key,
    required this.vehicles,
    this.onView,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<VehicleTableListWidget> createState() =>
      _VehicleTableListWidgetState();
}

class _VehicleTableListWidgetState extends State<VehicleTableListWidget> {
  String _search = '';
  String _statusFilter = '';
  String _capabilityFilter = '';

  @override
  Widget build(BuildContext context) {
    final vehicles = widget.vehicles.where((v) {
      final q = _search.toLowerCase();
      final matchQ = q.isEmpty ||
          v.plate.toLowerCase().contains(q) ||
          v.type.toLowerCase().contains(q) ||
          v.deviceImeis.any((i) => i.toLowerCase().contains(q)) ||
          v.capabilities.any((c) => c.toLowerCase().contains(q));

      final matchStatus = _statusFilter.isEmpty || v.status == _statusFilter;
      final matchCap =
          _capabilityFilter.isEmpty || v.capabilities.contains(_capabilityFilter);

      return matchQ && matchStatus && matchCap;
    }).toList();

    final capabilityOptions = {
      for (final v in widget.vehicles) ...v.capabilities
    }.toList()
      ..sort();

    return Column(
      children: [
        _Toolbar(
          onSearchChanged: (v) => setState(() => _search = v),
          onStatusChanged: (v) => setState(() => _statusFilter = v),
          onCapabilityChanged: (v) => setState(() => _capabilityFilter = v),
          capabilityOptions: capabilityOptions,
        ),
        const SizedBox(height: 12),
        if (vehicles.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(child: Text('No vehicles found')),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vehicles.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final v = vehicles[index];

              final typeLabel = v.type.toUpperCase();
              final statusLabel = v.status
                  .toString()
                  .replaceAll('_', ' ')
                  .split(' ')
                  .map((p) =>
              p.isEmpty ? '' : '${p[0]}${p.substring(1).toLowerCase()}')
                  .join(' ');

              var subtitle = '$typeLabel - $statusLabel';

              if (v.deviceImeis.isNotEmpty) {
                final first = v.deviceImeis.first;
                final extra = v.deviceImeis.length > 1
                    ? ' (+${v.deviceImeis.length - 1})'
                    : '';
                subtitle += ' - IoT: $first$extra';
              }

              return ListTile(
                title: Text(v.plate),
                subtitle: Text(subtitle),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility),
                      onPressed: widget.onView != null
                          ? () => widget.onView!(v)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: widget.onEdit != null
                          ? () => widget.onEdit!(v)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: widget.onDelete != null
                          ? () => widget.onDelete!(v)
                          : null,
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  final void Function(String) onSearchChanged;
  final void Function(String) onStatusChanged;
  final void Function(String) onCapabilityChanged;
  final List<String> capabilityOptions;

  const _Toolbar({
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onCapabilityChanged,
    required this.capabilityOptions,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search by plate, type…',
              ),
              onChanged: onSearchChanged,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'All statuses'),
                    value: '',
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('All statuses'),
                      ),
                      ...VehicleStatus.all.map(
                            (s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.replaceAll('_', ' ')),
                        ),
                      ),
                    ],
                    onChanged: (v) => onStatusChanged(v ?? ''),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration:
                    const InputDecoration(labelText: 'All capabilities'),
                    value: '',
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('All capabilities'),
                      ),
                      ...capabilityOptions.map(
                            (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        ),
                      ),
                    ],
                    onChanged: (v) => onCapabilityChanged(v ?? ''),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
