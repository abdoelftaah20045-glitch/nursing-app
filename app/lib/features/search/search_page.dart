import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/provider_match.dart';
import '../../data/repositories/matching_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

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
                    padding: const EdgeInsets.all(16),
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      match.displayName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  if (match.priceMinor != null)
                                    Text(
                                      formatMinor(
                                        match.priceMinor!,
                                        match.currency,
                                      ),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                ],
                              ),
                              if (match.headline != null)
                                Text(
                                  match.headline!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                [
                                  if (match.reviewsCount > 0)
                                    l10n.searchRatingValue(
                                      match.rating.toStringAsFixed(1),
                                      match.reviewsCount,
                                    ),
                                  if (match.distanceKm != null)
                                    l10n.searchDistance(
                                      match.distanceKm!.toStringAsFixed(1),
                                    ),
                                ].join(' — '),
                                style: theme.textTheme.bodySmall,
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
