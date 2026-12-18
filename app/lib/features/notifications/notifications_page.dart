import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/app_notification.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// قائمة الإشعارات: تُقرأ من قاعدة البيانات، وتُعلَّم كمقروءة عند الفتح.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  Future<List<AppNotification>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) {
      setState(() => _future = Future.value(const <AppNotification>[]));
      return;
    }
    setState(() {
      _future = ref
          .read(notificationsRepositoryProvider)
          .fetchForUser(userId);
    });
  }

  Future<void> _markRead(AppNotification notification) async {
    if (notification.isRead) return;
    try {
      await ref
          .read(notificationsRepositoryProvider)
          .markRead(notification.id);
      _load();
    } on NotificationsFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnexpected)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.notificationsTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: FutureBuilder<List<AppNotification>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          final items = snapshot.data ?? const <AppNotification>[];
          if (items.isEmpty) {
            return EmptyView(
              icon: Icons.notifications_none,
              title: l10n.notificationsEmpty,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    item.isRead
                        ? Icons.mark_email_read_outlined
                        : Icons.mark_email_unread_outlined,
                    color: item.isRead
                        ? theme.colorScheme.outline
                        : theme.colorScheme.primary,
                  ),
                  title: Text(notificationText(l10n, item)),
                  subtitle: Text(
                    '${item.createdAt.year}-${item.createdAt.month.toString().padLeft(2, '0')}-'
                    '${item.createdAt.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: item.isRead
                      ? null
                      : Chip(label: Text(l10n.notificationsUnread)),
                  onTap: () => _markRead(item),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// النص من مفتاح الترجمة، ومع أي مفتاح غير معروف نعرض وصفًا عامًا بدل فراغ.
String notificationText(AppLocalizations l10n, AppNotification notification) {
  return switch (notification.titleKey) {
    'notificationBookingRequested' => l10n.notificationBookingRequested,
    'notificationBookingConfirmed' => l10n.notificationBookingConfirmed,
    'notificationBookingCancelled' => l10n.notificationBookingCancelled,
    'notificationBookingCompleted' => l10n.notificationBookingCompleted,
    'notificationAccountVerified' => l10n.notificationAccountVerified,
    _ => l10n.notificationsTitle,
  };
}
