import 'package:flutter/material.dart';
import '../../domain/model/device.dart';

class DeviceTableListWidget extends StatefulWidget {
  final List<Device> devices;
  final void Function(Device)? onView;
  final void Function(Device)? onEdit;
  final void Function(Device)? onDelete;

  const DeviceTableListWidget({
    super.key,
    required this.devices,
    this.onView,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<DeviceTableListWidget> createState() =>
      _DeviceTableListWidgetState();
}

class _DeviceTableListWidgetState extends State<DeviceTableListWidget> {
  String _search = '';
  String _stateFilter = '';

  @override
  Widget build(BuildContext context) {
    final devices = widget.devices.where((d) {
      final q = _search.toLowerCase();
      final matchQ = q.isEmpty ||
          d.imei.toLowerCase().contains(q) ||
          (d.vehiclePlate ?? '').toLowerCase().contains(q);

      final currentState = d.online ? 'Online' : 'Offline';
      final matchState = _stateFilter.isEmpty || currentState == _stateFilter;
      return matchQ && matchState;
    }).toList();

    return Column(
      children: [
        _Toolbar(
          onSearchChanged: (v) => setState(() => _search = v),
          onStateChanged: (v) => setState(() => _stateFilter = v),
        ),
        const SizedBox(height: 12),
        if (devices.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(child: Text('No devices found')),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: devices.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final d = devices[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: d.online ? Colors.green : Colors.grey,
                  child: const Icon(Icons.memory, color: Colors.white),
                ),
                title: Text(d.imei),
                subtitle: Text(d.vehiclePlate ?? '—'),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility),
                      onPressed: widget.onView != null
                          ? () => widget.onView!(d)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: widget.onEdit != null
                          ? () => widget.onEdit!(d)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: widget.onDelete != null
                          ? () => widget.onDelete!(d)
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
  final void Function(String) onStateChanged;

  const _Toolbar({
    required this.onSearchChanged,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search by IMEI or vehicle…',
              ),
              onChanged: onSearchChanged,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'All states'),
              value: '',
              items: const [
                DropdownMenuItem(
                  value: '',
                  child: Text('All states'),
                ),
                DropdownMenuItem(
                  value: 'Online',
                  child: Text('Online'),
                ),
                DropdownMenuItem(
                  value: 'Offline',
                  child: Text('Offline'),
                ),
              ],
              onChanged: (v) => onStateChanged(v ?? ''),
            ),
          ],
        ),
      ),
    );
  }
}
