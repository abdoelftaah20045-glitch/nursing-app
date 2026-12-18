import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/review.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/bookings_repository.dart';
import '../../data/repositories/reviews_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';
import '../shell/home_bottom_bar.dart';

/// حجوزات المستخدم: القادمة والسابقة، بحالاتها الحقيقية من قاعدة البيانات.
class BookingsPage extends ConsumerStatefulWidget {
  const BookingsPage({super.key});

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  Future<List<BookingSummary>>? _future;

  /// تقييمات المريض على حجوزاته، مفتاحها معرّف الحجز.
  Map<String, Review> _reviews = const <String, Review>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final account = ref.read(sessionProvider).value;
    final userId = account?.session?.userId;
    final role = account?.primaryRole;
    final bookings = ref.read(bookingsRepositoryProvider);
    final nurses = ref.read(nurseRepositoryProvider);

    setState(() {
      _future = () async {
        if (userId == null) return <BookingSummary>[];
        switch (role) {
          case UserRole.patient:
            final items = await bookings.fetchForPatient(userId);
            final reviews = await ref
                .read(reviewsRepositoryProvider)
                .fetchForPatient(userId);
            _reviews = {for (final review in reviews) review.bookingId: review};
            return items;
          case UserRole.nurse:
            // الحجوزات مرتبطة بمقدّم الخدمة، لا بالملف الشخصي.
            final providerId = await nurses.fetchProviderId(userId);
            if (providerId == null) return <BookingSummary>[];
            return bookings.fetchForProvider(providerId);
          case UserRole.agencyStaff:
          case UserRole.hospitalStaff:
          case UserRole.superAdmin:
          case null:
            return <BookingSummary>[];
        }
      }();
    });
  }

  Future<void> _changeStatus(BookingSummary booking, String status) async {
    try {
      await ref
          .read(bookingsRepositoryProvider)
          .updateStatus(booking.id, status);
      _load();
    } on BookingsFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnexpected)),
        );
      }
    }
  }

  /// تقييم زيارة مكتملة: نجوم + ملاحظة اختيارية. القاعدة ترفض التقييم قبل الاكتمال.
  Future<void> _rate(BookingSummary booking) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<({int rating, String? comment})>(
      context: context,
      builder: (context) => const _RatingDialog(),
    );
    if (result == null) return;

    try {
      await ref
          .read(reviewsRepositoryProvider)
          .create(
            bookingId: booking.id,
            rating: result.rating,
            comment: result.comment,
          );
      _load();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.reviewsSaved)));
      }
    } on ReviewsFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.bookingsTitle,
      bottomBar: HomeBottomBar(
        index: 1,
        homeRoute: homeRouteForRole(
          ref.read(sessionProvider).value?.primaryRole,
        ),
      ),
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
      body: FutureBuilder<List<BookingSummary>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error is BookingsFailure
                  ? l10n.errorNetwork
                  : l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          final bookings = snapshot.data ?? const <BookingSummary>[];
          if (bookings.isEmpty) {
            return EmptyView(
              icon: Icons.event_busy_outlined,
              title: l10n.bookingsEmpty,
            );
          }

          final upcoming = bookings.where((b) => b.isActive).toList();
          final history = bookings.where((b) => b.isFinished).toList();

          final role = ref.read(sessionProvider).value?.primaryRole;
          final canAct =
              role == UserRole.nurse ||
              role == UserRole.agencyStaff ||
              role == UserRole.hospitalStaff;

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(text: '${l10n.bookingsUpcoming} (${upcoming.length})'),
                    Tab(text: '${l10n.bookingsHistory} (${history.length})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _BookingList(
                        items: upcoming,
                        emptyLabel: l10n.bookingsEmpty,
                        canAct: canAct,
                        onAction: _changeStatus,
                        reviews: _reviews,
                      ),
                      _BookingList(
                        items: history,
                        emptyLabel: l10n.bookingsEmpty,
                        canAct: false,
                        onAction: _changeStatus,
                        reviews: _reviews,
                        onRate: role == UserRole.patient ? _rate : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.items,
    required this.emptyLabel,
    this.canAct = false,
    this.onAction,
    this.reviews = const <String, Review>{},
    this.onRate,
  });

  final List<BookingSummary> items;
  final String emptyLabel;
  final bool canAct;
  final void Function(BookingSummary, String)? onAction;
  final Map<String, Review> reviews;
  final void Function(BookingSummary)? onRate;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyView(icon: Icons.event_note_outlined, title: emptyLabel);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _BookingCard(
        booking: items[index],
        canAct: canAct,
        onAction: onAction,
        review: reviews[items[index].id],
        onRate: onRate,
      ),
    );
  }
}

/// لون شارة الحالة: تحذير للطلب الجديد، أساسي للجاري، نجاح للمكتمل، خطأ للملغي.
Color _statusColor(BuildContext context, String status) {
  final scheme = Theme.of(context).colorScheme;
  final statusColors = AppStatusColors.of(context);
  return switch (status) {
    'requested' => statusColors.warning,
    'confirmed' || 'in_progress' => scheme.primary,
    'completed' => statusColors.success,
    _ => scheme.error,
  };
}

Color _statusSurface(BuildContext context, String status) {
  final scheme = Theme.of(context).colorScheme;
  final statusColors = AppStatusColors.of(context);
  return switch (status) {
    'requested' => statusColors.warningSurface,
    'confirmed' || 'in_progress' => scheme.primaryContainer,
    'completed' => statusColors.successSurface,
    _ => scheme.errorContainer,
  };
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    this.canAct = false,
    this.onAction,
    this.review,
    this.onRate,
  });

  final BookingSummary booking;
  final bool canAct;
  final void Function(BookingSummary, String)? onAction;
  final Review? review;
  final void Function(BookingSummary)? onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final start = booking.scheduledStart;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.go('${Routes.bookingDetails}?booking=${booking.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      booking.serviceName ?? l10n.bookingsTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusSurface(context, booking.status),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      bookingStatusText(l10n, booking.status),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: _statusColor(context, booking.status),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (start != null)
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label:
                      '${start.year}-${start.month.toString().padLeft(2, '0')}-'
                      '${start.day.toString().padLeft(2, '0')} • '
                      '${start.hour.toString().padLeft(2, '0')}:'
                      '${start.minute.toString().padLeft(2, '0')}',
                ),
              if (booking.providerName != null)
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: booking.providerName!,
                ),
              _InfoRow(
                icon: Icons.payments_outlined,
                label: formatMinor(booking.priceMinor, booking.currency),
                emphasize: true,
              ),
              if (canAct && booking.status == 'requested' && onAction != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Flexible(
                        child: FilledButton(
                          onPressed: () => onAction!(booking, 'confirmed'),
                          child: Text(l10n.bookingAccept),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: OutlinedButton(
                          onPressed: () => onAction!(booking, 'declined'),
                          child: Text(l10n.bookingDecline),
                        ),
                      ),
                    ],
                  ),
                ),
              if (canAct && booking.status == 'confirmed' && onAction != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.tonal(
                      onPressed: () => onAction!(booking, 'in_progress'),
                      child: Text(l10n.bookingStart),
                    ),
                  ),
                ),
              if (canAct && booking.status == 'in_progress' && onAction != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      onPressed: () => onAction!(booking, 'completed'),
                      child: Text(l10n.bookingComplete),
                    ),
                  ),
                ),
              if (review != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      for (var star = 1; star <= 5; star++)
                        Icon(
                          star <= review!.rating
                              ? Icons.star
                              : Icons.star_border,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                    ],
                  ),
                ),
              if (review == null &&
                  onRate != null &&
                  booking.status == 'completed')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: () => onRate!(booking),
                      icon: const Icon(Icons.rate_review_outlined),
                      label: Text(l10n.reviewsAction),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// السعر يُخزَّن بالقرش؛ يُعرض هنا بلا أي حساب عملة في الكود.
String formatMinor(int minor, String currency) {
  final whole = minor ~/ 100;
  final fraction = (minor % 100).toString().padLeft(2, '0');
  return '$whole.$fraction $currency';
}

String bookingStatusText(AppLocalizations l10n, String status) =>
    switch (status) {
      'requested' => l10n.bookingStatusRequested,
      'confirmed' => l10n.bookingStatusConfirmed,
      'in_progress' => l10n.bookingStatusInProgress,
      'completed' => l10n.bookingStatusCompleted,
      'cancelled' => l10n.bookingStatusCancelled,
      'declined' => l10n.bookingStatusDeclined,
      'no_show' => l10n.bookingStatusNoShow,
      _ => status,
    };

/// نافذة التقييم: خمس نجوم وملاحظة اختيارية. تحتفظ بحالتها بنفسها.
class _RatingDialog extends StatefulWidget {
  const _RatingDialog();

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  final TextEditingController _comment = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.reviewsDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: l10n.reviewsYourRating(star),
                  onPressed: () => setState(() => _rating = star),
                  icon: Icon(star <= _rating ? Icons.star : Icons.star_border),
                ),
            ],
          ),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 2000,
            decoration: InputDecoration(labelText: l10n.reviewsComment),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final text = _comment.text.trim();
            Navigator.of(
              context,
            ).pop((rating: _rating, comment: text.isEmpty ? null : text));
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

/// سطر معلومة داخل كارت الحجز: أيقونة صغيرة + نص.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: emphasize
                ? theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
