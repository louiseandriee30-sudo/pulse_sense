import 'package:material_ui/material_ui.dart';

import 'models/pulse_models.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/local_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PulseSenseApp());
}

class PulseSenseApp extends StatefulWidget {
  const PulseSenseApp({super.key});

  @override
  State<PulseSenseApp> createState() => _PulseSenseAppState();
}

class _PulseSenseAppState extends State<PulseSenseApp> {
  final _store = LocalPulseStore();
  late final Future<void> _loadFuture = _loadSavedData();
  Map<String, AlertStatus> _statuses = {};
  List<CareLog> _logs = [];
  String? _caregiverName;

  Future<void> _loadSavedData() async {
    _statuses = await _store.loadStatuses();
    _logs = await _store.loadLogs();
  }

  AlertStatus _statusFor(Patient patient) =>
      _statuses[patient.id] ??
      (patient.status == HealthStatus.normal
          ? AlertStatus.resolved
          : AlertStatus.active);

  Future<void> _setAlertStatus(Patient patient, AlertStatus status) async {
    final updated = {..._statuses, patient.id: status};
    await _store.saveStatuses(updated);
    if (!mounted) return;
    setState(() => _statuses = updated);
  }

  Future<void> _saveLog(CareLog log) async {
    final updatedLogs = [log, ..._logs];
    final updatedStatuses = {..._statuses, log.patientId: AlertStatus.resolved};
    await _store.saveLogs(updatedLogs);
    await _store.saveStatuses(updatedStatuses);
    if (!mounted) return;
    setState(() {
      _logs = updatedLogs;
      _statuses = updatedStatuses;
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PulseSense',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: FutureBuilder<void>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load saved PulseSense data.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.red),
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            ),
          );
        }
        final screen = _caregiverName == null
            ? LoginScreen(
                onLogin: (name) => setState(() => _caregiverName = name),
              )
            : HomeScreen(
                caregiverName: _caregiverName!,
                statuses: {for (final p in samplePatients) p.id: _statusFor(p)},
                logs: _logs,
                onLogout: () => setState(() => _caregiverName = null),
                onStatusChanged: _setAlertStatus,
                onLogSaved: _saveLog,
              );
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.015, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_caregiverName == null ? 'login' : 'dashboard'),
            child: screen,
          ),
        );
      },
    ),
  );
}
