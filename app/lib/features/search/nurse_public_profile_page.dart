import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/nurse_public_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';

/// بروفايل الممرض كما يراه المريض: بيانات عامة، أسعار، تقييمات، وزر حجز.
class NursePublicProfilePage extends ConsumerStatefulWidget {
  const NursePublicProfilePage({required this.providerId, super.key});

  final String providerId;

  @override
  ConsumerState<NursePublicProfilePage> createState() =>
      _NursePublicProfilePageState();
}

class _NursePublicProfilePageState
    extends ConsumerState<NursePublicProfilePage> {
  Future<NursePublicProfile?>? _future;

  @override
  void initState() {
    super.initState();
    _future = ref
        .read(publicProfileRepositoryProvider)
        .fetch(widget.providerId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<NursePublicProfile?>(
      future: _future,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.nursePublicTitle),
            leading: IconButton(
              tooltip: l10n.commonBack,
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          bottomNavigationBar: profile == null
              ? null
              : SafeArea(
                  minimum: AppSpacing.screen,
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      '${Routes.searchBooking}?provider=${profile.providerId}',
                    ),
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(l10n.nursePublicBook),
                  ),
                ),
          body: loading
              ? LoadingView(message: l10n.commonLoading)
              : snapshot.hasError
              ? ErrorView(
                  message: l10n.errorNetwork,
                  retryLabel: l10n.commonRetry,
                  onRetry: () => setState(
                    () => _future = ref
                        .read(publicProfileRepositoryProvider)
                        .fetch(widget.providerId),
                  ),
                )
              : profile == null
              ? EmptyView(
                  icon: Icons.person_off_outlined,
                  title: l10n.nursePublicMissing,
                )
              : ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _Header(profile: profile),
                    Padding(
                      padding: AppSpacing.screen,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatsRow(profile: profile),
                          if (profile.about != null) ...[
                            const SizedBox(height: AppSpacing.l),
                            _SectionTitle(text: l10n.nursePublicAbout),
                            const SizedBox(height: AppSpacing.s),
                            Text(
                              profile.about!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                          if (profile.credentials.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.l),
                            _SectionTitle(text: l10n.nursePublicCredentials),
                            const SizedBox(height: AppSpacing.s),
                            for (final credential in profile.credentials)
                              _CredentialRow(credential: credential),
                          ],
                          if (profile.services.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.l),
                            _SectionTitle(text: l10n.nursePublicServices),
                            const SizedBox(height: AppSpacing.s),
                            for (final service in profile.services)
                              Card(
                                margin: const EdgeInsets.only(
                                  bottom: AppSpacing.s,
                                ),
                                child: ListTile(
                                  title: Text(service.name),
                                  trailing: Text(
                                    service.priceMinor == null
                                        ? l10n.nursePublicAskPrice
                                        : formatMinor(
                                            service.priceMinor!,
                                            service.currency,
                                          ),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  onTap: () => context.push(
                                    '${Routes.searchBooking}?provider=${profile.providerId}',
                                  ),
                                ),
                              ),
                          ],
                          if (profile.area != null) ...[
                            const SizedBox(height: AppSpacing.l),
                            _SectionTitle(text: l10n.nursePublicArea),
                            const SizedBox(height: AppSpacing.s),
                            Row(
                              children: [
                                Icon(
                                  Icons.place_outlined,
                                  size: AppSizes.icon,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.s),
                                Expanded(
                                  child: Text(
                                    [
                                      profile.area!.governorate,
                                      profile.area!.city,
                                      ...profile.area!.neighborhoods,
                                    ].join(' • '),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.nursePublicAreaNote,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (profile.reviews.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.l),
                            _SectionTitle(text: l10n.nursePublicReviews),
                            const SizedBox(height: AppSpacing.s),
                            for (final review in profile.reviews)
                              _ReviewCard(review: review),
                          ],
                          const SizedBox(height: AppSpacing.l),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final NursePublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);

    return Column(
      children: [
        Container(
          height: AppSizes.cover,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [theme.colorScheme.primary, AppColors.brandDark],
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -AppSizes.avatarLarge / 2),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: AppSizes.avatarLarge / 2,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    profile.name.isEmpty ? '•' : profile.name.characters.first,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      profile.name,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (profile.isVerified) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.verified_rounded,
                      size: AppSizes.icon,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
              if (profile.headline != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  child: Text(
                    profile.headline!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var star = 1; star <= 5; star++)
                    Icon(
                      star <= profile.rating.round()
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: AppSizes.icon,
                      color: status.warning,
                    ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${profile.rating.toStringAsFixed(1)} (${profile.reviewsCount})',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});

  final NursePublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          stat('${profile.yearsExperience}', l10n.nursePublicYears),
          stat('${profile.completedVisits}', l10n.nursePublicVisits),
          stat(
            profile.responseMinutes == null
                ? '—'
                : l10n.nursePublicMinutes(profile.responseMinutes!),
            l10n.nursePublicResponse,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({required this.credential});

  final PublicCredential credential;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            credential.verified
                ? Icons.verified_user_outlined
                : Icons.hourglass_bottom,
            size: AppSizes.icon,
            color: credential.verified ? status.success : status.warning,
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(credential.title, style: theme.textTheme.titleSmall),
                Text(
                  [
                    if (credential.issuer != null) credential.issuer!,
                    if (credential.year != null) '${credential.year}',
                    credential.verified
                        ? l10n.nursePublicVerified
                        : l10n.nursePublicPending,
                  ].join(' • '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final PublicReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);
    final date = review.createdAt;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(review.authorName, style: theme.textTheme.titleSmall),
                const SizedBox(width: AppSpacing.s),
                for (var star = 1; star <= 5; star++)
                  Icon(
                    star <= review.rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 14,
                    color: status.warning,
                  ),
                const Spacer(),
                if (date != null)
                  Text(
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
                    '${date.day.toString().padLeft(2, '0')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (review.comment != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(review.comment!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
