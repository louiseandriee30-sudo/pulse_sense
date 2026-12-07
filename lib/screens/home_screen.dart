import 'package:material_ui/material_ui.dart';

import '../models/pulse_models.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import 'patient_details_screen.dart';
import 'record_action_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.caregiverName,
    required this.statuses,
    required this.logs,
    required this.onLogout,
    required this.onStatusChanged,
    required this.onLogSaved,
  });

  final String caregiverName;
  final Map<String, AlertStatus> statuses;
  final List<CareLog> logs;
  final VoidCallback onLogout;
  final Future<void> Function(Patient patient, AlertStatus status)
  onStatusChanged;
  final Future<void> Function(CareLog log) onLogSaved;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPatient(Patient patient) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PatientDetailsScreen(
          patient: patient,
          alertStatus: widget.statuses[patient.id] ?? AlertStatus.active,
          onStatusChanged: (status) => widget.onStatusChanged(patient, status),
          onRecordAction: () => _openRecordAction(patient),
        ),
      ),
    );
  }

  Future<bool> _openRecordAction(Patient patient) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            RecordActionScreen(patient: patient, onSubmit: widget.onLogSaved),
      ),
    );
    return submitted ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final activeAlerts = widget.statuses.values
        .where((status) => status != AlertStatus.resolved)
        .length;
    final criticalAlerts = samplePatients
        .where(
          (patient) =>
              patient.status == HealthStatus.critical &&
              widget.statuses[patient.id] != AlertStatus.resolved,
        )
        .length;

    final pages = [
      DashboardTab(
        caregiverName: widget.caregiverName,
        statuses: widget.statuses,
        activeAlerts: activeAlerts,
        criticalAlerts: criticalAlerts,
        onOpenPatient: _openPatient,
        onOpenAlerts: () => setState(() => _selectedTab = 1),
        onLogout: widget.onLogout,
      ),
      AlertsTab(statuses: widget.statuses, onOpenPatient: _openPatient),
      PatientsTab(statuses: widget.statuses, onOpenPatient: _openPatient),
      LogsTab(logs: widget.logs),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Patients',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Logs',
          ),
        ],
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  const DashboardTab({
    super.key,
    required this.caregiverName,
    required this.statuses,
    required this.activeAlerts,
    required this.criticalAlerts,
    required this.onOpenPatient,
    required this.onOpenAlerts,
    required this.onLogout,
  });

  final String caregiverName;
  final Map<String, AlertStatus> statuses;
  final int activeAlerts;
  final int criticalAlerts;
  final ValueChanged<Patient> onOpenPatient;
  final VoidCallback onOpenAlerts;
  final VoidCallback onLogout;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterPatients(samplePatients, _query);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _NavyHeader(
            title: 'PulseSense',
            subtitle: 'Welcome, ${widget.caregiverName}',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: widget.onOpenAlerts,
                  tooltip: 'View alerts',
                  icon: Badge(
                    isLabelVisible: widget.activeAlerts > 0,
                    label: Text('${widget.activeAlerts}'),
                    child: const Icon(
                      Icons.notifications_none,
                      color: Colors.white,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Account options',
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'logout') widget.onLogout();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'logout', child: Text('Log out')),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      label: 'Assigned Patients',
                      value: '${samplePatients.length}',
                      icon: Icons.people_alt_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      label: 'Active Alerts',
                      value: '${widget.activeAlerts}',
                      icon: Icons.notifications_active_outlined,
                      emphasis: widget.activeAlerts > 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      label: 'Critical',
                      value: '${widget.criticalAlerts}',
                      icon: Icons.error_outline,
                      critical: widget.criticalAlerts > 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search patient ID or name...',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 17),
              const SectionHeading(
                title: 'Patient Monitoring',
                subtitle: 'Sample readings · device integration coming later',
              ),
              const SizedBox(height: 11),
              if (filtered.isEmpty)
                const _EmptyState(
                  icon: Icons.person_search_outlined,
                  message: 'No patients match your search.',
                )
              else
                ...filtered.map(
                  (patient) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PatientCard(
                      patient: patient,
                      alertStatus:
                          widget.statuses[patient.id] ?? AlertStatus.active,
                      onTap: () => widget.onOpenPatient(patient),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AlertsTab extends StatefulWidget {
  const AlertsTab({
    super.key,
    required this.statuses,
    required this.onOpenPatient,
  });

  final Map<String, AlertStatus> statuses;
  final ValueChanged<Patient> onOpenPatient;

  @override
  State<AlertsTab> createState() => _AlertsTabState();
}

class _AlertsTabState extends State<AlertsTab> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final patients = samplePatients.where((patient) {
      final status =
          widget.statuses[patient.id] ??
          (patient.status == HealthStatus.normal
              ? AlertStatus.resolved
              : AlertStatus.active);
      if (_filter == 'Active') return status == AlertStatus.active;
      if (_filter == 'Acknowledged') return status == AlertStatus.acknowledged;
      if (_filter == 'Resolved') return status == AlertStatus.resolved;
      return true;
    }).toList();
    return Column(
      children: [
        const _PageHeader(
          title: 'Alerts',
          subtitle: 'Sample patient events · not live sensor alerts',
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: ['All', 'Active', 'Acknowledged', 'Resolved']
                .map(
                  (filter) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                      selectedColor: AppColors.softOrange,
                      side: BorderSide(
                        color: _filter == filter
                            ? AppColors.orange
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: _filter == filter
                            ? AppColors.navy
                            : AppColors.muted,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: patients.isEmpty
              ? const _EmptyState(
                  icon: Icons.notifications_off_outlined,
                  message: 'No alerts in this category.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: patients.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 11),
                  itemBuilder: (context, index) {
                    final patient = patients[index];
                    return AlertCard(
                      patient: patient,
                      alertStatus:
                          widget.statuses[patient.id] ?? AlertStatus.resolved,
                      onTap: () => widget.onOpenPatient(patient),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class PatientsTab extends StatefulWidget {
  const PatientsTab({
    super.key,
    required this.statuses,
    required this.onOpenPatient,
  });

  final Map<String, AlertStatus> statuses;
  final ValueChanged<Patient> onOpenPatient;

  @override
  State<PatientsTab> createState() => _PatientsTabState();
}

class _PatientsTabState extends State<PatientsTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patients = _filterPatients(samplePatients, _query);
    return Column(
      children: [
        const _PageHeader(
          title: 'Patients',
          subtitle: 'Your assigned patient list',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search by name or patient ID',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: patients.isEmpty
              ? const _EmptyState(
                  icon: Icons.person_search_outlined,
                  message: 'No patients match your search.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: patients.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 11),
                  itemBuilder: (context, index) => PatientCard(
                    patient: patients[index],
                    alertStatus:
                        widget.statuses[patients[index].id] ??
                        (patients[index].status == HealthStatus.normal
                            ? AlertStatus.resolved
                            : AlertStatus.active),
                    onTap: () => widget.onOpenPatient(patients[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class LogsTab extends StatelessWidget {
  const LogsTab({super.key, required this.logs});

  final List<CareLog> logs;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _PageHeader(
        title: 'Care Logs',
        subtitle: 'Documented patient responses',
      ),
      Expanded(
        child: logs.isEmpty
            ? const _EmptyState(
                icon: Icons.assignment_outlined,
                message: 'Submitted caregiver actions will appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: logs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (context, index) => _LogCard(log: logs[index]),
              ),
      ),
    ],
  );
}

class _LogCard extends StatelessWidget {
  const _LogCard({required this.log});

  final CareLog log;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _LogDetailsSheet(log: log),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${log.patientId} · ${log.patientName}',
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const StatusBadge(label: 'Resolved', color: AppColors.green),
              ],
            ),
            const SizedBox(height: 8),
            Text(log.alertType, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 7),
            Text(
              formatDateTime(log.recordedAt),
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 9),
            Text(
              '${log.actions.length} action${log.actions.length == 1 ? '' : 's'} recorded',
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              log.observations,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.text, height: 1.35),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LogDetailsSheet extends StatelessWidget {
  const _LogDetailsSheet({required this.log});

  final CareLog log;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Care record · ${log.patientId}',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text('${log.patientName} · ${formatDateTime(log.recordedAt)}'),
          const SizedBox(height: 18),
          const _SheetLabel('Alert'),
          Text(log.alertType),
          const SizedBox(height: 16),
          const _SheetLabel('Actions performed'),
          ...log.actions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text('• $action'),
            ),
          ),
          const SizedBox(height: 16),
          const _SheetLabel('Observations'),
          Text(log.observations),
          const SizedBox(height: 16),
          const _SheetLabel('Resolution status'),
          Text(log.resolutionStatus),
        ],
      ),
    ),
  );
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.muted,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class PatientCard extends StatelessWidget {
  const PatientCard({
    super.key,
    required this.patient,
    required this.alertStatus,
    required this.onTap,
  });

  final Patient patient;
  final AlertStatus alertStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(patient.status);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'ID: ${patient.id}',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                StatusBadge(label: patient.status.label, color: color),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              patient.name,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Heart Rate',
                    value: '${patient.heartRate} BPM',
                  ),
                ),
                Expanded(
                  child: _Metric(label: 'SpO₂', value: '${patient.spo2}%'),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Skin Temp',
                    value: '${patient.temperature.toStringAsFixed(1)} °C',
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                Icon(
                  patient.connected
                      ? Icons.bluetooth_connected
                      : Icons.bluetooth_disabled,
                  size: 16,
                  color: patient.connected ? AppColors.green : AppColors.red,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    patient.connected
                        ? 'Connected · ${patient.lastUpdated}'
                        : 'Disconnected',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ),
                StatusBadge(
                  label: _alertStatusLabel(alertStatus),
                  color: _alertStatusColor(alertStatus),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 34,
                  child: FilledButton(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Details',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.patient,
    required this.alertStatus,
    required this.onTap,
  });

  final Patient patient;
  final AlertStatus alertStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final critical = patient.status == HealthStatus.critical;
    final color = alertStatus == AlertStatus.resolved
        ? AppColors.green
        : critical
        ? AppColors.red
        : AppColors.orange;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.warning_amber_rounded, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${patient.id} · ${patient.name}',
                            style: const TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        StatusBadge(
                          label: critical ? 'Critical' : 'Warning',
                          color: critical ? AppColors.red : AppColors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      patient.alertReason,
                      style: const TextStyle(color: AppColors.text),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${patient.heartRate} BPM · SpO₂ ${patient.spo2}%  ·  ${patient.lastUpdated}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Triggered ${formatDateTime(DateTime.now())}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 9),
                    StatusBadge(
                      label: _alertStatusLabel(alertStatus),
                      color: _alertStatusColor(alertStatus),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.emphasis = false,
    this.critical = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool emphasis;
  final bool critical;

  @override
  Widget build(BuildContext context) {
    final color = critical
        ? AppColors.red
        : emphasis
        ? AppColors.orange
        : AppColors.navy;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 9),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 3),
        Text(
          subtitle!,
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ],
    ],
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: .18)),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ],
  );
}

class _NavyHeader extends StatelessWidget {
  const _NavyHeader({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      18,
      MediaQuery.paddingOf(context).top + 13,
      12,
      20,
    ),
    decoration: const BoxDecoration(
      color: AppColors.navy,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
    ),
    child: Row(
      children: [
        const BrandMark(size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        trailing,
      ],
    ),
  );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(
      20,
      MediaQuery.paddingOf(context).top + 17,
      20,
      18,
    ),
    decoration: const BoxDecoration(
      color: AppColors.navy,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

String _alertStatusLabel(AlertStatus status) => switch (status) {
  AlertStatus.active => 'Active',
  AlertStatus.acknowledged => 'Acknowledged',
  AlertStatus.resolved => 'Resolved',
};

Color _alertStatusColor(AlertStatus status) => switch (status) {
  AlertStatus.active => AppColors.orange,
  AlertStatus.acknowledged => AppColors.navyLight,
  AlertStatus.resolved => AppColors.green,
};

Color statusColor(HealthStatus status) => switch (status) {
  HealthStatus.normal => AppColors.green,
  HealthStatus.warning => AppColors.orange,
  HealthStatus.critical => AppColors.red,
};

List<Patient> _filterPatients(List<Patient> patients, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return patients;
  return patients
      .where(
        (patient) =>
            patient.id.toLowerCase().contains(normalized) ||
            patient.name.toLowerCase().contains(normalized),
      )
      .toList();
}

extension on HealthStatus {
  String get label => switch (this) {
    HealthStatus.normal => 'Normal',
    HealthStatus.warning => 'Warning',
    HealthStatus.critical => 'Critical',
  };
}
