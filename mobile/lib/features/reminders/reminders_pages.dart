import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/user_db.dart';
import '../../core/notify/alerts.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import '../prayer/adhan_pages.dart';

/// Monday first, matching bit 0 of the weekday mask.
const _daysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String daysText(BuildContext context, int mask) => mask == 127
    ? context.tr('يومياً', 'Every day')
    : [
        for (var i = 0; i < 7; i++)
          if (mask & (1 << i) != 0) (context.isAr ? _daysAr : _daysEn)[i]
      ].join(context.tr('، ', ', '));

class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), set = ref.read(settingsProvider.notifier).set, db = ref.watch(userDbProvider);
    final items = ref.watch(personalProvider).value ?? const [];
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        PhotoHeader(
            image: context.isDark ? 'madinah_dusk' : 'madinah_day',
            height: 200,
            title: context.tr('التذكيرات', 'Reminders'),
            slogan: false,
            alignment: const Alignment(0, .2),
            start: CircleAction('settings', label: context.tr('إعدادات الإشعارات', 'Notification settings'), onTap: () => context.push('/notifications')),
            end: CircleAction('bell', label: context.tr('صندوق الإشعارات', 'Inbox'), onTap: () => context.push('/inbox'))),
        Padding(
          padding: pagePadding(context),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (kIsWeb) const WebAlertsNote(),
            SwitchTile(
                icon: 'mosque',
                title: context.tr('مواقيت الصلاة', 'Prayer times'),
                subtitle: context.tr('تنبيه قبل الأذان بـ ${minutesAr(s.minutesBefore)} وعند الأذان والإقامة',
                    '${s.minutesBefore} minutes before, at adhan and at iqama'),
                value: s.prayerAlerts,
                onTap: () => context.push('/prayer-alerts'),
                onChanged: (v) => set({'prayerAlerts': v})),
            SwitchTile(
                icon: 'tasbih',
                title: context.tr('تذكيرات إسلامية متنوعة', 'Islamic reminders'),
                subtitle: context.tr('ذكر واستغفار وصلاة على النبي ﷺ خلال اليوم', 'Short reminders during the day'),
                value: s.reminders,
                onTap: () => context.push('/notifications'),
                onChanged: (v) => set({'reminders': v})),
            SectionTitle(context.tr('تذكيراتي', 'My reminders'), icon: 'calendar'),
            for (final r in items)
              SwitchTile(
                  icon: r.icon,
                  title: r.title,
                  subtitle: '${clock(context, r.minute)} · ${daysText(context, r.days)}',
                  value: r.enabled,
                  onTap: () => context.push('/reminders/edit/${r.id}'),
                  onChanged: (v) async {
                    await (db.update(db.personalReminders)..where((t) => t.id.equals(r.id)))
                        .write(PersonalRemindersCompanion(enabled: Value(v)));
                    await ref.read(alertsProvider).reschedule();
                  }),
            const SizedBox(height: 6),
            GoldButton(context.tr('إضافة تذكير', 'Add reminder'), icon: 'plus', onPressed: () => context.push('/reminders/new')),
          ]),
        ),
      ]),
    );
  }
}

class ReminderEditPage extends ConsumerStatefulWidget {
  const ReminderEditPage({super.key, this.id});
  final int? id;
  @override
  ConsumerState<ReminderEditPage> createState() => _ReminderEditPageState();
}

class _ReminderEditPageState extends ConsumerState<ReminderEditPage> {
  final _form = GlobalKey<FormState>(), _title = TextEditingController(), _body = TextEditingController();
  int _minute = 9 * 60, _days = 127;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _load();
  }

  Future<void> _load() async {
    final db = ref.read(userDbProvider);
    final r = await (db.select(db.personalReminders)..where((t) => t.id.equals(widget.id!))).getSingleOrNull();
    if (!mounted) return;
    if (r == null) return goBack(context);
    setState(() {
      _title.text = r.title;
      _body.text = r.body;
      _minute = r.minute;
      _days = r.days;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_days == 0) return toast(context, context.tr('اختر يوماً واحداً على الأقل.', 'Choose at least one day.'));
    final db = ref.read(userDbProvider), title = _title.text.trim();
    final row = PersonalRemindersCompanion(
        title: Value(title),
        body: Value(_body.text.trim().isEmpty ? title : _body.text.trim()),
        minute: Value(_minute),
        days: Value(_days));
    if (widget.id == null) {
      await db.into(db.personalReminders).insert(row);
    } else {
      await (db.update(db.personalReminders)..where((t) => t.id.equals(widget.id!))).write(row);
    }
    ref.read(alertsProvider).reschedule();
    if (mounted) goBack(context);
  }

  Future<void> _delete() async {
    if (!await confirm(context, context.tr('حذف هذا التذكير؟', 'Delete this reminder?'), context.tr('حذف', 'Delete'))) return;
    final db = ref.read(userDbProvider);
    await (db.delete(db.personalReminders)..where((t) => t.id.equals(widget.id!))).go();
    ref.read(alertsProvider).reschedule();
    if (mounted) goBack(context);
  }

  @override
  Widget build(BuildContext context) => SubPage(
        title: widget.id == null ? context.tr('إضافة تذكير', 'Add reminder') : context.tr('تعديل التذكير', 'Edit reminder'),
        actions: [
          if (widget.id != null) IconButton(tooltip: context.tr('حذف', 'Delete'), icon: const SIcon('trash'), onPressed: _delete)
        ],
        bottom: GoldButton(context.tr('حفظ', 'Save'), onPressed: _save),
        children: [
          Form(
              key: _form,
              child: Column(children: [
                TextFormField(
                    controller: _title,
                    maxLength: 80,
                    decoration: InputDecoration(labelText: context.tr('العنوان', 'Title')),
                    validator: (v) => (v ?? '').trim().isEmpty ? context.tr('اكتب عنوان التذكير', 'Enter a title') : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: _body,
                    maxLength: 240,
                    maxLines: 3,
                    decoration: InputDecoration(labelText: context.tr('نص التذكير (اختياري)', 'Message (optional)'))),
              ])),
          const SizedBox(height: 8),
          RowTile(
              icon: 'clock',
              title: context.tr('الوقت', 'Time'),
              value: clock(context, _minute),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: _minute ~/ 60, minute: _minute % 60));
                if (t != null) setState(() => _minute = t.hour * 60 + t.minute);
              }),
          SectionTitle(context.tr('التكرار', 'Repeat'), icon: 'repeat'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilterChip(
                label: Text(context.tr('كل الأيام', 'Every day')),
                selected: _days == 127,
                onSelected: (v) => setState(() => _days = v ? 127 : 0)),
            for (var i = 0; i < 7; i++)
              FilterChip(
                  label: Text((context.isAr ? _daysAr : _daysEn)[i]),
                  selected: _days & (1 << i) != 0,
                  onSelected: (_) => setState(() => _days ^= 1 << i)),
          ]),
        ],
      );
}
