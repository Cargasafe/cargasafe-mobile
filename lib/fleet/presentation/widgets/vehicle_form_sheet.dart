import 'package:flutter/material.dart';
import '../../domain/model/vehicle.dart';
import '../../domain/model/vehicle_status.dart';
import '../../domain/model/vehicle_type.dart';

Future<Vehicle?> showVehicleFormBottomSheet(
    BuildContext context, {
      Vehicle? initial,
    }) {
  return showModalBottomSheet<Vehicle>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => VehicleFormSheet(initial: initial),
  );
}

class VehicleFormSheet extends StatefulWidget {
  final Vehicle? initial;

  const VehicleFormSheet({super.key, this.initial});

  @override
  State<VehicleFormSheet> createState() => _VehicleFormSheetState();
}

class _VehicleFormSheetState extends State<VehicleFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _plateCtrl;
  late TextEditingController _odometerCtrl;
  late TextEditingController _capabilitiesCtrl;
  String _type = VehicleType.truck;
  String _status = VehicleStatus.inService;

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _plateCtrl = TextEditingController(text: v?.plate ?? '');
    _odometerCtrl =
        TextEditingController(text: v != null ? '${v.odometerKm}' : '0');
    _type = v?.type ?? VehicleType.truck;
    _status = v?.status ?? VehicleStatus.inService;
    _capabilitiesCtrl =
        TextEditingController(text: v?.capabilities.join(', ') ?? '');
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _odometerCtrl.dispose();
    _capabilitiesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final caps = _capabilitiesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final odometer = int.tryParse(_odometerCtrl.text.trim()) ?? 0;

    final result = Vehicle(
      id: widget.initial?.id,
      plate: _plateCtrl.text.trim().toUpperCase(),
      type: _type,
      capabilities: caps,
      status: _status,
      odometerKm: odometer,
      deviceImeis: widget.initial?.deviceImeis ?? const [],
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
                isEdit ? 'Edit vehicle' : 'Create vehicle',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Plate (no editable en modo edición, igual que en web)
              TextFormField(
                controller: _plateCtrl,
                decoration: InputDecoration(
                  labelText: 'Plate',
                  hintText: 'ABC-123',
                  helperText: isEdit ? 'Plate cannot be edited' : null,
                ),
                enabled: !isEdit,
                textCapitalization: TextCapitalization.characters,
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required field' : null,
              ),
              const SizedBox(height: 12),

              // Vehicle type
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Vehicle type'),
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
              const SizedBox(height: 12),

              // Status
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: VehicleStatus.all
                    .map(
                      (s) => DropdownMenuItem(
                    value: s,
                    child: Text(s.replaceAll('_', ' ')),
                  ),
                )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
              const SizedBox(height: 12),

              // Odometer
              TextFormField(
                controller: _odometerCtrl,
                decoration: const InputDecoration(
                  labelText: 'Odometer (km)',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

              // Capabilities (texto libre por ahora)
              TextFormField(
                controller: _capabilitiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Capabilities',
                  hintText: 'refrigerated, gps_only, box...',
                ),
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
