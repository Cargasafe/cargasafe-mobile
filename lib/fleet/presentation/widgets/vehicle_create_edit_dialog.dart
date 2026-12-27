import 'package:flutter/material.dart';

import '../../domain/model/vehicle.dart';
import '../../domain/model/vehicle_status.dart';
import '../../domain/model/vehicle_type.dart';

class VehicleCreateEditDialog extends StatefulWidget {
  const VehicleCreateEditDialog({super.key, this.initial});

  final Vehicle? initial;

  static Future<Vehicle?> show(BuildContext context, {Vehicle? initial}) {
    return showDialog<Vehicle>(
      context: context,
      builder: (_) => VehicleCreateEditDialog(initial: initial),
    );
  }

  @override
  State<VehicleCreateEditDialog> createState() =>
      _VehicleCreateEditDialogState();
}

class _VehicleCreateEditDialogState extends State<VehicleCreateEditDialog> {
  final _form = GlobalKey<FormState>();

  late String _plate;
  late String _type;
  late String _status;
  late TextEditingController _odometerCtrl;
  final Set<String> _capabilities = {};

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _plate = v?.plate ?? '';
    _type = v?.type ?? VehicleType.truck;
    _status = v?.status ?? VehicleStatus.inService;
    _odometerCtrl =
        TextEditingController(text: (v?.odometerKm ?? 0).toString());
    _capabilities.addAll(v?.capabilities ?? const []);
  }

  @override
  void dispose() {
    _odometerCtrl.dispose();
    super.dispose();
  }

  String _titleCase(String s) => s
      .split('_')
      .map((p) =>
  p.isEmpty ? '' : '${p[0]}${p.substring(1).toLowerCase()}')
      .join(' ');

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    const caps = <String>[
      'REFRIGERATED',
      'BOX',
      'GPS_ONLY',
      'HEAVY_LOAD',
      'FRAGILE_CARGO',
    ];

    return AlertDialog(
      title: Text(isEdit ? 'Edit Vehicle' : 'Add Vehicle'),
      content: Form(
        key: _form,
        child: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Plate (read-only when editing)
                TextFormField(
                  initialValue: _plate,
                  enabled: !isEdit, // 👈 no editable en modo edición
                  decoration: InputDecoration(
                    labelText: 'Plate',
                    helperText:
                    isEdit ? 'Plate cannot be edited' : null,
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
                  onSaved: (v) {
                    // Si es edición, mantenemos la placa original
                    _plate = isEdit ? _plate : v!.trim();
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: VehicleType.all
                      .map(
                        (t) => DropdownMenuItem(
                      value: t,
                      child: Text(t),
                    ),
                  )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _type = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: VehicleStatus.all
                      .map(
                        (s) => DropdownMenuItem(
                      value: s,
                      child: Text(_titleCase(s)),
                    ),
                  )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _odometerCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                  const InputDecoration(labelText: 'Odometer (km)'),
                  onSaved: (v) =>
                  _odometerCtrl.text = (v ?? '').trim(),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: -6,
                    children: caps.map((c) {
                      final sel = _capabilities.contains(c);
                      return FilterChip(
                        label: Text(c),
                        selected: sel,
                        onSelected: (s) => setState(
                              () => s
                              ? _capabilities.add(c)
                              : _capabilities.remove(c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState?.validate() != true) return;
            _form.currentState!.save();

            final odometer =
                int.tryParse(_odometerCtrl.text.trim()) ?? 0;

            final vehicle = Vehicle(
              id: widget.initial?.id,
              plate: _plate.toUpperCase(),
              type: _type,
              capabilities: _capabilities.toList(),
              status: _status,
              odometerKm: odometer,
              deviceImeis: widget.initial?.deviceImeis ?? const [],
            );

            Navigator.pop(context, vehicle);
          },
          child: Text(isEdit ? 'Update' : 'Create'),
        ),
      ],
    );
  }
}
