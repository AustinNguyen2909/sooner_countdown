import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/time/recurrence.dart';
import '../../paywall/domain/entitlement.dart';
import '../domain/event.dart';
import 'event_editor_controller.dart';

/// Create and edit.
///
/// **No ad may appear in, interrupt, or follow this flow** (§13.2). There is
/// deliberately no ad widget anywhere in this file, and the router marks this
/// route as the editor surface so the interstitial policy suppresses itself on
/// the way out.
class EventEditorView extends ConsumerStatefulWidget {
  const EventEditorView({super.key, this.eventId});

  final String? eventId;

  @override
  ConsumerState<EventEditorView> createState() => _EventEditorViewState();
}

class _EventEditorViewState extends ConsumerState<EventEditorView> {
  EventEditorController? _controller;

  @override
  Widget build(BuildContext context) {
    // Wait for the stored event before building the form, so the fields are
    // never populated from an empty draft and then jump.
    if (widget.eventId != null && _controller == null) {
      final event = ref.watch(eventByIdProvider(widget.eventId!));
      return event.when(
        loading: () => const _Loading(),
        error: (error, _) => _Failed(error: error),
        data: (value) {
          if (value == null) return const _Failed(error: 'Event not found');
          _controller = createEventEditorController(ref, existing: value);
          return _form(_controller!);
        },
      );
    }

    _controller ??= createEventEditorController(ref);
    return _form(_controller!);
  }

  Widget _form(EventEditorController controller) {
    final canUseFormats = ref
        .watch(entitlementRepositoryProvider)
        .allows(PremiumFeature.customDisplayFormat);

    return ValueListenableBuilder<EventDraft>(
      valueListenable: controller,
      builder: (context, draft, _) => Scaffold(
        appBar: AppBar(
          title: Text(draft.isNew ? 'New countdown' : 'Edit countdown'),
          actions: [
            TextButton(
              onPressed: draft.isValid ? () => _save(controller) : null,
              child: const Text('Save'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              initialValue: draft.title,
              decoration: const InputDecoration(
                labelText: 'What are you counting down to?',
                counterText: '',
              ),
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              onChanged: controller.setTitle,
            ),
            const SizedBox(height: 24),

            _DateSection(draft: draft, controller: controller),
            const SizedBox(height: 8),

            SwitchListTile(
              title: const Text('Count working days only'),
              // Says "working days", not "business days": v1 does not subtract
              // public holidays (§7.4).
              subtitle: const Text(
                'Weekends are skipped. Public holidays are not.',
              ),
              value: draft.workingDaysOnly,
              onChanged: (enabled) =>
                  controller.setWorkingDays(enabled: enabled),
            ),

            SwitchListTile(
              title: const Text('Pin to widgets'),
              value: draft.isPinned,
              onChanged: controller.setPinned,
            ),

            const Divider(height: 32),
            _RepeatSection(draft: draft, controller: controller),

            const Divider(height: 32),
            _RemindersSection(draft: draft, controller: controller),

            const Divider(height: 32),
            _DisplayFormatSection(
              draft: draft,
              controller: controller,
              enabled: canUseFormats,
            ),

            const SizedBox(height: 16),
            TextFormField(
              initialValue: draft.notes,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 4,
              onChanged: controller.setNotes,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(EventEditorController controller) async {
    final saved = await controller.save();
    if (!mounted) return;

    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a title and a date first.')),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class _DateSection extends StatelessWidget {
  const _DateSection({required this.draft, required this.controller});

  final EventDraft draft;
  final EventEditorController controller;

  @override
  Widget build(BuildContext context) {
    final isAllDay = draft.kind == EventKind.allDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<EventKind>(
          segments: const [
            ButtonSegment(value: EventKind.allDay, label: Text('All day')),
            ButtonSegment(value: EventKind.timed, label: Text('At a time')),
          ],
          selected: {draft.kind},
          onSelectionChanged: (selection) {
            final kind = selection.first;
            final seed =
                draft.localDate ??
                draft.instantUtc?.toLocal() ??
                DateTime.now();
            if (kind == EventKind.allDay) {
              controller.setAllDay(seed);
            } else {
              controller.setTimed(seed);
            }
          },
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(isAllDay ? 'Date' : 'Date and time'),
          subtitle: Text(_describe(draft)),
          trailing: const Icon(Icons.edit_calendar_outlined),
          onTap: () => _pick(context, isAllDay: isAllDay),
        ),
      ],
    );
  }

  String _describe(EventDraft draft) {
    if (draft.kind == EventKind.allDay) {
      final date = draft.localDate;
      return date == null
          ? 'Not set'
          : '${date.day}/${date.month}/${date.year}';
    }
    final instant = draft.instantUtc?.toLocal();
    return instant == null
        ? 'Not set'
        : '${instant.day}/${instant.month}/${instant.year} '
              '${instant.hour.toString().padLeft(2, '0')}:'
              '${instant.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pick(BuildContext context, {required bool isAllDay}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: draft.localDate ?? draft.instantUtc?.toLocal() ?? now,
      // Count-up from past events is a first-class feature, so past dates are
      // selectable.
      firstDate: DateTime(now.year - 50),
      lastDate: DateTime(now.year + 50),
    );
    if (date == null) return;

    if (isAllDay) {
      controller.setAllDay(date);
      return;
    }

    if (!context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(draft.instantUtc?.toLocal() ?? now),
    );
    if (time == null) return;

    controller.setTimed(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }
}

class _RepeatSection extends StatelessWidget {
  const _RepeatSection({required this.draft, required this.controller});

  final EventDraft draft;
  final EventEditorController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Repeat', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Never'),
              selected: draft.recurrence == null,
              onSelected: (_) => controller.setRecurrence(null),
            ),
            for (final freq in RecurrenceFreq.values)
              ChoiceChip(
                label: Text(_label(freq)),
                selected: draft.recurrence?.freq == freq,
                onSelected: (_) =>
                    controller.setRecurrence(Recurrence(freq: freq)),
              ),
          ],
        ),
      ],
    );
  }

  String _label(RecurrenceFreq freq) => switch (freq) {
    RecurrenceFreq.daily => 'Daily',
    RecurrenceFreq.weekly => 'Weekly',
    RecurrenceFreq.monthly => 'Monthly',
    RecurrenceFreq.yearly => 'Yearly',
  };
}

class _RemindersSection extends ConsumerWidget {
  const _RemindersSection({required this.draft, required this.controller});

  final EventDraft draft;
  final EventEditorController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canUseCustom = ref
        .watch(entitlementRepositoryProvider)
        .allows(PremiumFeature.customReminderOffset);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Remind me', style: TextStyle(fontWeight: FontWeight.w600)),
        for (final kind in ReminderKind.values)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_label(kind)),
            subtitle: kind == ReminderKind.custom && !canUseCustom
                ? const Text('Premium')
                : null,
            value: draft.reminders.any((r) => r.kind == kind),
            onChanged: kind == ReminderKind.custom && !canUseCustom
                ? null
                : (_) async {
                    // Permission is requested at the first reminder-setting
                    // action, not at launch (§8.1).
                    await ref
                        .read(notificationServiceProvider)
                        .requestPermissions();
                    controller.toggleReminder(kind);
                  },
          ),
      ],
    );
  }

  String _label(ReminderKind kind) => switch (kind) {
    ReminderKind.atTime => 'When it happens',
    ReminderKind.oneDayBefore => 'One day before',
    ReminderKind.oneWeekBefore => 'One week before',
    ReminderKind.custom => 'A custom time before',
  };
}

class _DisplayFormatSection extends StatelessWidget {
  const _DisplayFormatSection({
    required this.draft,
    required this.controller,
    required this.enabled,
  });

  final EventDraft draft;
  final EventEditorController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Show as',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            if (!enabled) ...[
              const SizedBox(width: 8),
              const Chip(
                label: Text('Premium'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final format in DisplayFormat.values)
              ChoiceChip(
                label: Text(_label(format)),
                selected: draft.displayFormat == format,
                onSelected: enabled
                    ? (_) => controller.setDisplayFormat(format)
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  String _label(DisplayFormat format) => switch (format) {
    DisplayFormat.auto => 'Automatic',
    DisplayFormat.days => 'Days',
    DisplayFormat.monthsDays => 'Months and days',
    DisplayFormat.full => 'Everything',
    DisplayFormat.hms => 'Hours, minutes, seconds',
  };
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _Failed extends StatelessWidget {
  const _Failed({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(child: Text('$error')),
  );
}
