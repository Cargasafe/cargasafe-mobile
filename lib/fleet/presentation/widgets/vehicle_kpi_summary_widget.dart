import 'package:flutter/material.dart';

class VehicleKpiSummaryWidget extends StatelessWidget {
  final int inService;
  final int outOfService;
  final int maintenance;
  final int retired;

  const VehicleKpiSummaryWidget({
    super.key,
    required this.inService,
    required this.outOfService,
    required this.maintenance,
    required this.retired,
  });

  @override
  Widget build(BuildContext context) {
    const spacing = 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        // En pantallas “normales” de móvil usamos 2 columnas
        // (si estuvieras en tablet grande podrías subir a 4 si quieres)
        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;

        final itemWidth = (constraints.maxWidth -
            spacing * (crossAxisCount - 1)) /
            crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            _KpiCard(
              width: itemWidth,
              title: 'In Service',
              value: inService,
              subtitle: 'active assignments',
            ),
            _KpiCard(
              width: itemWidth,
              title: 'Out of Service',
              value: outOfService,
              subtitle: 'vehicles currently out of service',
            ),
            _KpiCard(
              width: itemWidth,
              title: 'In Maintenance',
              value: maintenance,
              subtitle: 'vehicles currently under maintenance',
            ),
            _KpiCard(
              width: itemWidth,
              title: 'Retired',
              value: retired,
              subtitle: 'no longer available in the fleet',
            ),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final double width;
  final String title;
  final int value;
  final String subtitle;

  const _KpiCard({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        elevation: 1,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
