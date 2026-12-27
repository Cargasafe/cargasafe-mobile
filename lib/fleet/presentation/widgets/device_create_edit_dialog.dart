import 'package:flutter/material.dart';

import '../../domain/model/device.dart';

class DeviceCreateEditDialog extends StatefulWidget {
  const DeviceCreateEditDialog({
    super.key,
    this.initial,
  });

  final Device? initial;

  static Future<Device?> show(BuildContext context, {Device? initial}) {
    return showDialog<Device>(
      context: context,
      builder: (_) => DeviceCreateEditDialog(initial: initial),
    );
  }

  @override
  State<DeviceCreateEditDialog> createState() =>
      _DeviceCreateEditDialogState();
}

class _DeviceCreateEditDialogState extends State<DeviceCreateEditDialog> {
  final _form = GlobalKey<FormState>();

  late String _imei;
  late String _firmware;
  bool _online = false;
  String? _vehiclePlate; // solo para preservar valor existente

  @override
  void initState() {
    super.initState();
    _imei = widget.initial?.imei ?? '';
    _firmware = widget.initial?.firmware ?? 'v1.0.0';
    _online = widget.initial?.online ?? false;
    _vehiclePlate = widget.initial?.vehiclePlate;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Device' : 'Register Device'),
      content: Form(
        key: _form,
        child: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // IMEI (read-only when editing)
              TextFormField(
                initialValue: _imei,
                enabled: !isEdit, // 👈 no editable en modo edición
                decoration: InputDecoration(
                  labelText: 'IMEI',
                  helperText:
                  isEdit ? 'IMEI cannot be edited' : null,
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
                onSaved: (v) {
                  // Si es edición, mantenemos el IMEI original
                  _imei = isEdit ? _imei : v!.trim();
                },
              ),
              TextFormField(
                initialValue: _firmware,
                decoration: const InputDecoration(labelText: 'Firmware'),
                onSaved: (v) => _firmware = (v ?? '').trim(),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Online'),
                value: _online,
                onChanged: (b) => setState(() => _online = b),
              ),
            ],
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

            final result = Device(
              id: widget.initial?.id,
              imei: _imei,
              firmware: _firmware,
              online: _online,
              vehiclePlate: _vehiclePlate,
            );

            Navigator.pop(context, result);
          },
          child: Text(isEdit ? 'Update' : 'Create'),
        ),
      ],
    );
  }
}
