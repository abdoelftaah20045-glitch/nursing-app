import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/provider_match.dart';
import '../../data/repositories/matching_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';
import '../shell/home_bottom_bar.dart';

/// البحث والمطابقة: تصفية بالسعر والتقييم، وترتيب، وأسباب مطابقة واضحة.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({this.serviceId, super.key});

  final String? serviceId;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  Future<List<ProviderMatch>>? _future;
  String _sort = 'best';
  double? _minRating;
  int? _maxPriceMinor;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final repository = ref.read(matchingRepositoryProvider);
    setState(() {
      _future = repository.search(
        serviceId: widget.serviceId,
        minRating: _minRating,
        maxPriceMinor: _maxPriceMinor,
        sort: _sort,
      );
    });
  }

  String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
    'verified' => l10n.reasonVerified,
    'has_availability' => l10n.reasonAvailability,
    'rated' => l10n.reasonRated,
    'nearby' => l10n.reasonNearby,
    'has_price' => l10n.reasonHasPrice,
    _ => reason,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.searchTitle,
      bottomBar: HomeBottomBar(
        index: 2,
        homeRoute: homeRouteForRole(
          ref.read(sessionProvider).value?.primaryRole,
        ),
      ),
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
              return;
            }
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _sort,
                      decoration: InputDecoration(
                        labelText: l10n.searchSortLabel,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'best',
                          child: Text(l10n.searchSortBest),
                        ),
                        DropdownMenuItem(
                          value: 'price',
                          child: Text(l10n.searchSortPrice),
                        ),
                        DropdownMenuItem(
                          value: 'rating',
                          child: Text(l10n.searchSortRating),
                        ),
                      ],
                      onChanged: (value) {
                        _sort = value ?? 'best';
                        _load();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<double?>(
                      initialValue: _minRating,
                      decoration: InputDecoration(
                        labelText: l10n.searchMinRating,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(l10n.searchRatingAny),
                        ),
                        const DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                        const DropdownMenuItem(value: 4.5, child: Text('4.5+')),
                      ],
                      onChanged: (value) {
                        _minRating = value;
                        _load();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<ProviderMatch>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return LoadingView(message: l10n.commonLoading);
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: snapshot.error is MatchingFailure
                          ? l10n.errorNetwork
                          : l10n.errorUnexpected,
                      retryLabel: l10n.commonRetry,
                      onRetry: _load,
                    );
                  }
                  final matches = snapshot.data ?? const <ProviderMatch>[];
                  if (matches.isEmpty) {
                    return EmptyView(
                      icon: Icons.person_search_outlined,
                      title: l10n.searchEmpty,
                    );
                  }

                  return ListView.separated(
                    padding: AppSpacing.screen,
                    itemCount: matches.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Text(
                          l10n.searchResultsCount(matches.length),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                      }
                      final match = matches[index - 1];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push(
                            '${Routes.nursePublicProfile}?provider=${match.providerId}',
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundColor:
                                          theme.colorScheme.primaryContainer,
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: AppSizes.iconLarge,
                                        color: theme
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  match.displayName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                              ),
                                              if (match.isVerified) ...[
                                                const SizedBox(width: 4),
                                                Icon(
                                                  Icons.verified_rounded,
                                                  size: 16,
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            match.headline ?? l10n.searchTitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (match.priceMinor != null)
                                      Text(
                                        formatMinor(
                                          match.priceMinor!,
                                          match.currency,
                                        ),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (match.reviewsCount > 0)
                                      _MetaPill(
                                        icon: Icons.star_rounded,
                                        label: l10n.searchRatingValue(
                                          match.rating.toStringAsFixed(1),
                                          match.reviewsCount,
                                        ),
                                      )
                                    else
                                      _MetaPill(
                                        icon: Icons.star_border_rounded,
                                        label: l10n.searchRatingAny,
                                      ),
                                    if (match.distanceBand != null)
                                      _MetaPill(
                                        icon: Icons.place_outlined,
                                        label: l10n.searchDistanceBand(
                                          match.distanceBand!,
                                        ),
                                      ),
                                    if (match.hasAvailability)
                                      _MetaPill(
                                        icon: Icons.event_available_outlined,
                                        label: l10n.reasonAvailability,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person_outline_rounded,
                                      size: AppSizes.icon,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      l10n.searchViewProfile,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.chevron_left,
                                      size: AppSizes.icon,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: () => context.push(
                                      '${Routes.searchBooking}?provider=${match.providerId}',
                                    ),
                                    child: Text(l10n.searchBookAction),
                                  ),
                                ),
                                if (match.matchReasons.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final reason in match.matchReasons)
                                        Chip(
                                          label: Text(
                                            _reasonLabel(l10n, reason),
                                            style: theme.textTheme.labelSmall,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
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
      ),
    );
  }
}

/// شريحة معلومة صغيرة داخل كارت الممرض: أيقونة + نص.
class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
