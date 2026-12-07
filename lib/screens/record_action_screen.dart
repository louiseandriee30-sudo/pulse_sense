import 'package:material_ui/material_ui.dart';

import '../models/pulse_models.dart';
import '../theme/app_theme.dart';

class RecordActionScreen extends StatefulWidget {
  const RecordActionScreen({
    super.key,
    required this.patient,
    required this.onSubmit,
  });

  final Patient patient;
  final Future<void> Function(CareLog log) onSubmit;

  @override
  State<RecordActionScreen> createState() => _RecordActionScreenState();
}

class _RecordActionScreenState extends State<RecordActionScreen> {
  static const _actions = [
    'Patient Calmed Down',
    'Medication Administered',
    'Checked Vital Signs',
    'First Aid Applied',
    'Coached Breathing',
    'Relocated to Quieter Space',
  ];

  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final Set<String> _selectedActions = {};
  bool _submitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedActions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one action performed.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    final log = CareLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      patientId: widget.patient.id,
      patientName: widget.patient.name,
      alertType: widget.patient.alertReason,
      actions: _selectedActions.toList(),
      observations: _notesController.text.trim(),
      recordedAt: DateTime.now(),
      resolutionStatus: 'Resolved',
    );
    await widget.onSubmit(log);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Care log saved and alert resolved.'),
        backgroundColor: AppColors.green,
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    return Scaffold(
      appBar: AppBar(title: const Text('Record Action Taken')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, color: AppColors.navy),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.id,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            patient.name,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.schedule,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        formatDateTime(DateTime.now()),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Triggered Alert',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            patient.alertReason,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'HR ${patient.heartRate} BPM · SpO₂ ${patient.spo2}% · Temp ${patient.temperature.toStringAsFixed(1)} °C',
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
            const SizedBox(height: 18),
            const Text(
              'Quick Actions',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Select all actions performed',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              runSpacing: 0,
              children: _actions
                  .map(
                    (action) => FilterChip(
                      label: Text(action),
                      selected: _selectedActions.contains(action),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _selectedActions.add(action);
                        } else {
                          _selectedActions.remove(action);
                        }
                      }),
                      selectedColor: AppColors.softOrange,
                      checkmarkColor: AppColors.orange,
                      side: BorderSide(
                        color: _selectedActions.contains(action)
                            ? AppColors.orange
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: _selectedActions.contains(action)
                            ? AppColors.navy
                            : AppColors.text,
                        fontWeight: _selectedActions.contains(action)
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              'Notes / Handover Observations',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              minLines: 5,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Describe the patient’s state, behavior, and actions taken...',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter observations before submitting.'
                  : null,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(
                _submitting ? 'Saving...' : 'Submit Log & Clear Alert',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.text,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _submitting
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: const Text(
                'Cancel & Return',
                style: TextStyle(color: AppColors.navy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
