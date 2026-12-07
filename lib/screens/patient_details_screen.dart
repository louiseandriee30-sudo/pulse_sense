import 'package:material_ui/material_ui.dart';

import '../models/pulse_models.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class PatientDetailsScreen extends StatefulWidget {
  const PatientDetailsScreen({
    super.key,
    required this.patient,
    required this.alertStatus,
    required this.onStatusChanged,
    required this.onRecordAction,
  });

  final Patient patient;
  final AlertStatus alertStatus;
  final Future<void> Function(AlertStatus status) onStatusChanged;
  final Future<bool> Function() onRecordAction;

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  late AlertStatus _alertStatus = widget.alertStatus;
  bool _updating = false;

  Future<void> _acknowledge() async {
    if (_alertStatus != AlertStatus.active || _updating) return;
    setState(() => _updating = true);
    await widget.onStatusChanged(AlertStatus.acknowledged);
    if (!mounted) return;
    setState(() {
      _alertStatus = AlertStatus.acknowledged;
      _updating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    final statusColor = switch (_alertStatus) {
      AlertStatus.active =>
        patient.status == HealthStatus.critical
            ? AppColors.red
            : AppColors.orange,
      AlertStatus.acknowledged => AppColors.navyLight,
      AlertStatus.resolved => AppColors.green,
    };
    final statusLabel = switch (_alertStatus) {
      AlertStatus.active => 'Active',
      AlertStatus.acknowledged => 'Acknowledged',
      AlertStatus.resolved => 'Resolved',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Details'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: 'Close details',
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.navy.withValues(alpha: .08),
                    child: const Icon(Icons.person, color: AppColors.navy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.id,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(patient.name),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.bluetooth_connected,
                              size: 15,
                              color: patient.connected
                                  ? AppColors.green
                                  : AppColors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              patient.connected ? 'Connected' : 'Disconnected',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.wifi,
                              size: 15,
                              color: AppColors.navyLight,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Signal: ${patient.signal}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'Vital Signs',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _VitalCard(
                icon: Icons.favorite,
                label: 'Heart Rate',
                value: '${patient.heartRate} BPM',
                level: patient.heartRate > 100
                    ? 'High'
                    : patient.heartRate < 60
                    ? 'Low'
                    : 'Normal',
                alert: patient.heartRate > 100 || patient.heartRate < 60,
              ),
              _VitalCard(
                icon: Icons.air,
                label: 'Blood Oxygen',
                value: '${patient.spo2}% SpO₂',
                level: patient.spo2 < 94
                    ? 'Low'
                    : patient.spo2 > 100
                    ? 'High'
                    : 'Normal',
                alert: patient.spo2 < 94 || patient.spo2 > 100,
              ),
              _VitalCard(
                icon: Icons.thermostat,
                label: 'Skin Temperature',
                value: '${patient.temperature.toStringAsFixed(1)} °C',
                level: patient.temperature > 37.5 ? 'High' : 'Normal',
                alert: patient.temperature > 37.5,
              ),
              _VitalCard(
                icon: Icons.directions_run,
                label: 'Motion / Activity',
                value: patient.activity,
                level: patient.activity == 'Normal' ? 'Normal' : 'Warning',
                alert: patient.activity != 'Normal',
              ),
            ],
          ),
          const SizedBox(height: 17),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _alertStatus == AlertStatus.resolved
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_rounded,
                    color: statusColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Alert Status',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            StatusBadge(label: statusLabel, color: statusColor),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _alertStatus == AlertStatus.resolved
                              ? 'No active alert'
                              : patient.alertReason,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Started ${patient.lastUpdated}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 17),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Real-time Historical Chart',
                    style: TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 108,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _VitalChartPainter(
                        color: patient.status == HealthStatus.critical
                            ? AppColors.red
                            : AppColors.orange,
                      ),
                    ),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Last hour',
                        style: TextStyle(color: AppColors.muted, fontSize: 10),
                      ),
                      Text(
                        '08:40',
                        style: TextStyle(color: AppColors.muted, fontSize: 10),
                      ),
                      Text(
                        'Now',
                        style: TextStyle(color: AppColors.muted, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 17),
          FilledButton(
            onPressed: _alertStatus == AlertStatus.active && !_updating
                ? _acknowledge
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.text,
              disabledBackgroundColor: AppColors.green,
              disabledForegroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: Text(
              _alertStatus == AlertStatus.active
                  ? _updating
                        ? 'Updating...'
                        : 'Acknowledge Alert'
                  : _alertStatus == AlertStatus.acknowledged
                  ? 'Alert Acknowledged'
                  : 'Alert Resolved',
            ),
          ),
          const SizedBox(height: 9),
          OutlinedButton(
            onPressed: () async {
              final submitted = await widget.onRecordAction();
              if (!mounted || !submitted) return;
              setState(() => _alertStatus = AlertStatus.resolved);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: AppColors.navy),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text('Record Action Taken'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sample data for demonstration · not live device readings',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.level,
    required this.alert,
  });

  final IconData icon;
  final String label;
  final String value;
  final String level;
  final bool alert;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: (alert ? AppColors.orange : AppColors.green)
                      .withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: alert ? AppColors.orange : AppColors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: alert ? AppColors.orange : AppColors.text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          StatusBadge(
            label: level,
            color: alert ? AppColors.orange : AppColors.green,
          ),
        ],
      ),
    ),
  );
}

class _VitalChartPainter extends CustomPainter {
  const _VitalChartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var row = 1; row < 4; row++) {
      final y = size.height * row / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const values = [
      .61,
      .52,
      .66,
      .48,
      .57,
      .41,
      .7,
      .53,
      .59,
      .31,
      .49,
      .43,
      .73,
      .47,
      .57,
      .36,
      .62,
      .51,
      .67,
      .42,
      .54,
      .33,
      .6,
      .48,
      .69,
      .44,
      .56,
    ];
    final line = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(
        size.width * i / (values.length - 1),
        size.height * values[i],
      );
      if (i == 0) {
        line.moveTo(point.dx, point.dy);
      } else {
        line.lineTo(point.dx, point.dy);
      }
    }
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: .18), color.withValues(alpha: .01)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _VitalChartPainter oldDelegate) =>
      oldDelegate.color != color;
}
