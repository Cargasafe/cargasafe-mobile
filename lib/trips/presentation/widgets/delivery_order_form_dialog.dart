import 'package:flutter/material.dart';
import 'package:cargasafe/trips/domain/model/delivery_order.dart';
import 'package:cargasafe/trips/domain/model/delivery_order_status.dart';

class DeliveryOrderFormDialog extends StatefulWidget {
  final DeliveryOrder? initialOrder;
  final int sequenceNumber;

  const DeliveryOrderFormDialog({
    super.key,
    this.initialOrder,
    required this.sequenceNumber,
  });

  @override
  State<DeliveryOrderFormDialog> createState() =>
      _DeliveryOrderFormDialogState();
}

class _DeliveryOrderFormDialogState extends State<DeliveryOrderFormDialog> {
  late TextEditingController emailCtrl;
  late TextEditingController addressCtrl;
  late TextEditingController minTempCtrl;
  late TextEditingController maxTempCtrl;
  late TextEditingController minHumidityCtrl;
  late TextEditingController maxHumidityCtrl;
  late TextEditingController maxVibrationCtrl;
  late TextEditingController notesCtrl;

  @override
  void initState() {
    super.initState();
    final order = widget.initialOrder;

    emailCtrl = TextEditingController(text: order?.clientEmail ?? '');
    addressCtrl = TextEditingController(text: order?.address ?? '');
    minTempCtrl =
        TextEditingController(text: order?.minTemperature?.toString() ?? '');
    maxTempCtrl =
        TextEditingController(text: order?.maxTemperature?.toString() ?? '');
    minHumidityCtrl =
        TextEditingController(text: order?.minHumidity?.toString() ?? '');
    maxHumidityCtrl =
        TextEditingController(text: order?.maxHumidity?.toString() ?? '');
    maxVibrationCtrl =
        TextEditingController(text: order?.maxVibration?.toString() ?? '');
    notesCtrl = TextEditingController(text: order?.notes ?? '');
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    addressCtrl.dispose();
    minTempCtrl.dispose();
    maxTempCtrl.dispose();
    minHumidityCtrl.dispose();
    maxHumidityCtrl.dispose();
    maxVibrationCtrl.dispose();
    notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (emailCtrl.text.isEmpty || addressCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email and address are required'),
        ),
      );
      return;
    }

    final minTemp = double.tryParse(minTempCtrl.text.trim());
    final maxTemp = double.tryParse(maxTempCtrl.text.trim());
    final minHumidity = double.tryParse(minHumidityCtrl.text.trim());
    final maxHumidity = double.tryParse(maxHumidityCtrl.text.trim());
    final maxVibration = double.tryParse(maxVibrationCtrl.text.trim());

    final order = DeliveryOrder(
      id: widget.initialOrder?.id ?? 0,
      clientEmail: emailCtrl.text.trim(),
      address: addressCtrl.text.trim(),
      latitude: widget.initialOrder?.latitude ?? 0.0,
      longitude: widget.initialOrder?.longitude ?? 0.0,
      sequenceOrder: widget.initialOrder?.sequenceOrder ?? widget.sequenceNumber,
      arrivalAt: widget.initialOrder?.arrivalAt,
      notes: notesCtrl.text.trim(),
      maxHumidity: maxHumidity,
      minHumidity: minHumidity,
      maxTemperature: maxTemp,
      minTemperature: minTemp,
      maxVibration: maxVibration,
      tripId: widget.initialOrder?.tripId ?? 0,
      trip: widget.initialOrder?.trip,
      status: widget.initialOrder?.status ?? DeliveryOrderStatus.pending,
    );

    Navigator.of(context).pop(order);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add/edit delivery order',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Client Email
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Client Email *',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Address
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Address *',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Temperature Section
              Row(
                children: [
                  const Icon(Icons.thermostat, size: 20, color: Colors.orange),
                  const SizedBox(width: 8),
                  const Text(
                    'Temperature',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minTempCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Min tempe...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: maxTempCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Max temp...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Humidity Section
              Row(
                children: [
                  const Icon(Icons.opacity, size: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Humidity',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minHumidityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Min humidity',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: maxHumidityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Max humidity',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Vibration Section
              Row(
                children: [
                  const Icon(Icons.vibration, size: 20, color: Colors.red),
                  const SizedBox(width: 8),
                  const Text(
                    'Vibration',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: maxVibrationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Max vibration',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),

              // Notes Section
              const Text(
                'Notes',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  hintText: 'Take it easy!!!',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _save,
                      child: const Text(
                        'Save/Update',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
