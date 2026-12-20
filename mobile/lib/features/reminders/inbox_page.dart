import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/router.dart' show safeRoute;
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/db/user_db.dart';
import '../../core/notify/default_reminders.dart';
import '../../l10n/l10n.dart';

class InboxPage extends ConsumerWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(userDbProvider), now = DateTime.now();
    final items = (ref.watch(inboxProvider).value ?? const []).where((m) => !m.at.isAfter(now)).toList();
    final f = DateFormat('d MMM، h:mm a', context.isAr ? 'ar' : 'en');
    return SubPage(
        title: context.tr('الإشعارات', 'Notifications'),
        actions: [
          if (items.any((m) => !m.read))
            IconButton(
                tooltip: context.tr('تعليم الكل كمقروء', 'Mark all as read'),
                icon: const SIcon('check'),
                onPressed: () => (db.update(db.inbox)..where((t) => t.at.isSmallerOrEqualValue(now)))
                    .write(const InboxCompanion(read: Value(true)))),
        ],
        children: [
          if (items.isEmpty) EmptyState(context.tr('لا توجد إشعارات بعد.', 'No notifications yet.'), icon: 'bell'),
          for (final m in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                  radius: 16,
                  gold: !m.read,
                  onTap: () {
                    (db.update(db.inbox)..where((t) => t.id.equals(m.id))).write(const InboxCompanion(read: Value(true)));
                    if (m.route != '/inbox') context.push(safeRoute(m.route));
                  },
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SIcon(defaultCategories[m.category]?.$3 ?? 'bell', size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.title, style: TextStyle(color: context.c.gold, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(m.body, style: const TextStyle(fontSize: 16, height: 1.7)),
                      Text(f.format(m.at), style: TextStyle(color: context.c.muted, fontSize: 12)),
                    ])),
                  ])),
            ),
        ]);
  }
}
