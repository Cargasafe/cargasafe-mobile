import 'package:flutter/material.dart';
import '../../domain/model/device.dart';

Future<Device?> showDeviceFormBottomSheet(
    BuildContext context, {
      Device? initial,
    }) {
  return showModalBottomSheet<Device>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DeviceFormSheet(initial: initial),
  );
}

class DeviceFormSheet extends StatefulWidget {
  final Device? initial;

  const DeviceFormSheet({super.key, this.initial});

  @override
  State<DeviceFormSheet> createState() => _DeviceFormSheetState();
}

class _DeviceFormSheetState extends State<DeviceFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _imeiCtrl;
  late TextEditingController _firmwareCtrl;
  late TextEditingController _vehiclePlateCtrl;
  bool _online = false;

  @override
  void initState() {
    super.initState();
    final d = widget.initial;
    _imeiCtrl = TextEditingController(text: d?.imei ?? '');
    _firmwareCtrl = TextEditingController(text: d?.firmware ?? 'v1.0.0');
    _vehiclePlateCtrl = TextEditingController(text: d?.vehiclePlate ?? '');
    _online = d?.online ?? false;
  }

  @override
  void dispose() {
    _imeiCtrl.dispose();
    _firmwareCtrl.dispose();
    _vehiclePlateCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final result = Device(
      id: widget.initial?.id,
      imei: _imeiCtrl.text.trim(),
      firmware: _firmwareCtrl.text.trim(),
      online: _online,
      vehiclePlate: _vehiclePlateCtrl.text.trim().isEmpty
          ? null
          : _vehiclePlateCtrl.text.trim(),
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // handle del bottom sheet
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                isEdit ? 'Edit IoT device' : 'Create IoT device',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // IMEI (no editable en modo edición, igual que en web)
              TextFormField(
                controller: _imeiCtrl,
                decoration: InputDecoration(
                  labelText: 'IMEI',
                  helperText: isEdit ? 'IMEI cannot be edited' : null,
                ),
                enabled: !isEdit,
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required field' : null,
              ),
              const SizedBox(height: 12),

              // Firmware
              TextFormField(
                controller: _firmwareCtrl,
                decoration: const InputDecoration(
                  labelText: 'Firmware',
                ),
              ),
              const SizedBox(height: 12),

              // Vehicle plate
              TextFormField(
                controller: _vehiclePlateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vehicle plate (optional)',
                ),
              ),
              const SizedBox(height: 12),

              // Online toggle
              SwitchListTile(
                title: const Text('Online'),
                value: _online,
                onChanged: (v) => setState(() => _online = v),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submit,
                    child: Text(isEdit ? 'Save' : 'Create'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
