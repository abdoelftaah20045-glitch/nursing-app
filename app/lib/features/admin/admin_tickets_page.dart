import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// تذاكر الدعم: رد عام، ملاحظة داخلية، وإغلاق.
/// الملاحظة الداخلية محجوبة عن صاحب التذكرة بسياسة RLS في القاعدة.
class AdminTicketsPage extends ConsumerStatefulWidget {
  const AdminTicketsPage({super.key, this.initialStatus = 'open'});

  final String initialStatus;

  @override
  ConsumerState<AdminTicketsPage> createState() => _AdminTicketsPageState();
}

class _AdminTicketsPageState extends ConsumerState<AdminTicketsPage> {
  late String _status;
  late Future<List<AdminTicketRow>> _future;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _future = _load();
  }

  Future<List<AdminTicketRow>> _load() =>
      ref.read(adminConsoleRepositoryProvider).fetchTickets(status: _status);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reply(AdminTicketRow ticket, {required bool internal}) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final body = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(internal ? l10n.adminInternalNote : l10n.adminReply),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              Navigator.of(context).pop(value.isEmpty ? null : value);
            },
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    if (body == null) return;
    try {
      await ref
          .read(adminConsoleRepositoryProvider)
          .replyToTicket(ticketId: ticket.id, body: body, internal: internal);
      _notify(l10n.adminReplySent);
    } catch (error) {
      _notify(l10n.adminActionFailed);
    }
  }

  Future<void> _close(AdminTicketRow ticket) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(adminConsoleRepositoryProvider)
          .updateTicket(ticketId: ticket.id, status: 'closed');
      _notify(l10n.adminTicketClosed);
      _reload();
    } catch (error) {
      _notify(l10n.adminActionFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const statuses = ['open', 'in_review', 'resolved', 'closed'];
    return AppScaffold(
      title: l10n.adminTicketsTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                for (final status in statuses)
                  ChoiceChip(
                    label: Text(_statusLabel(l10n, status)),
                    selected: _status == status,
                    onSelected: (_) {
                      setState(() {
                        _status = status;
                        _future = _load();
                      });
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AdminTicketRow>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: l10n.errorUnexpected,
                    retryLabel: l10n.commonRetry,
                    onRetry: _reload,
                  );
                }
                final tickets = snapshot.data ?? const <AdminTicketRow>[];
                if (tickets.isEmpty) {
                  return EmptyView(
                    icon: Icons.support_agent_outlined,
                    title: l10n.adminTicketsEmpty,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ticket.subject,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ticket.openedByName} • ${_statusLabel(l10n, ticket.status)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () =>
                                      _reply(ticket, internal: false),
                                  icon: const Icon(Icons.reply_rounded),
                                  label: Text(l10n.adminReply),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _reply(ticket, internal: true),
                                  icon: const Icon(Icons.note_alt_outlined),
                                  label: Text(l10n.adminInternalNote),
                                ),
                                if (ticket.status != 'closed')
                                  TextButton(
                                    onPressed: () => _close(ticket),
                                    child: Text(l10n.adminCloseTicket),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'in_review' => l10n.adminTicketStatusInReview,
    'resolved' => l10n.adminTicketStatusResolved,
    'closed' => l10n.adminTicketStatusClosed,
    _ => l10n.adminTicketStatusOpen,
  };
}
