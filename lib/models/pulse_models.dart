enum AlertStatus { active, acknowledged, resolved }

enum HealthStatus { normal, warning, critical }

class Patient {
  const Patient({
    required this.id,
    required this.name,
    required this.heartRate,
    required this.spo2,
    required this.temperature,
    required this.status,
    required this.activity,
    required this.lastUpdated,
    required this.signal,
    required this.connected,
  });

  final String id;
  final String name;
  final int heartRate;
  final int spo2;
  final double temperature;
  final HealthStatus status;
  final String activity;
  final String lastUpdated;
  final String signal;
  final bool connected;

  String get alertReason => switch (id) {
    'BH-105' => 'High Heart Rate & Low SpO₂',
    'BH-402' => 'Elevated Heart Rate',
    _ => 'No active alert',
  };
}

class CareLog {
  const CareLog({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.alertType,
    required this.actions,
    required this.observations,
    required this.recordedAt,
    required this.resolutionStatus,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String alertType;
  final List<String> actions;
  final String observations;
  final DateTime recordedAt;
  final String resolutionStatus;

  Map<String, Object?> toJson() => {
    'id': id,
    'patientId': patientId,
    'patientName': patientName,
    'alertType': alertType,
    'actions': actions,
    'observations': observations,
    'recordedAt': recordedAt.toIso8601String(),
    'resolutionStatus': resolutionStatus,
  };

  factory CareLog.fromJson(Map<String, Object?> json) => CareLog(
    id: json['id']! as String,
    patientId: json['patientId']! as String,
    patientName: json['patientName']! as String,
    alertType: json['alertType']! as String,
    actions: (json['actions']! as List<Object?>).cast<String>(),
    observations: json['observations']! as String,
    recordedAt: DateTime.parse(json['recordedAt']! as String),
    resolutionStatus: json['resolutionStatus']! as String,
  );
}

const samplePatients = [
  Patient(
    id: 'BH-402',
    name: 'Eleanor Brooks',
    heartRate: 92,
    spo2: 95,
    temperature: 37.1,
    status: HealthStatus.warning,
    activity: 'Restless',
    lastUpdated: '2 min ago',
    signal: 'Strong',
    connected: true,
  ),
  Patient(
    id: 'BH-105',
    name: 'Robert Chen',
    heartRate: 118,
    spo2: 91,
    temperature: 38.4,
    status: HealthStatus.critical,
    activity: 'Restless / Pacing',
    lastUpdated: 'Just now',
    signal: 'Strong',
    connected: true,
  ),
  Patient(
    id: 'BH-231',
    name: 'Amelia Johnson',
    heartRate: 74,
    spo2: 98,
    temperature: 36.5,
    status: HealthStatus.normal,
    activity: 'Normal',
    lastUpdated: '5 min ago',
    signal: 'Good',
    connected: true,
  ),
];

String formatDateTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '${local.month}/${local.day}/${local.year}, $hour:$minute $period';
}
