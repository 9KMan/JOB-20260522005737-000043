import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../bloc/expert_bloc.dart';
import '../../bloc/expert_event.dart';
import '../../bloc/expert_state.dart';

class ExpertDetailPage extends StatefulWidget {
  final String expertId;

  const ExpertDetailPage({super.key, required this.expertId});

  @override
  State<ExpertDetailPage> createState() => _ExpertDetailPageState();
}

class _ExpertDetailPageState extends State<ExpertDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ExpertBloc>().add(LoadExpertDetailEvent(widget.expertId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<ExpertBloc, ExpertState>(
        builder: (context, state) {
          if (state is ExpertLoading) {
            return const LoadingIndicator();
          }

          if (state is ExpertError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ExpertBloc>().add(LoadExpertDetailEvent(widget.expertId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ExpertDetailLoaded) {
            final expert = state.expert;
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppTheme.primaryColor.withOpacity(0.8),
                            AppTheme.backgroundColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile header
                        Center(
                          child: Column(
                            children: [
                              AvatarWidget(
                                avatarUrl: expert.avatarUrl,
                                name: expert.name,
                                size: 100,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                expert.name,
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  expert.category,
                                  style: const TextStyle(color: AppTheme.primaryColor),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  RatingStars(rating: expert.rating, size: 24),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${expert.rating.toStringAsFixed(1)} (${expert.totalReviews} reviews)',
                                    style: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Price card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Call Rate',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${AppConstants.currencySymbol}${expert.pricePerMinute.toStringAsFixed(0)}/min',
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        color: AppTheme.secondaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: expert.isAvailable
                                        ? AppTheme.successColor.withOpacity(0.2)
                                        : AppTheme.textHint.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: expert.isAvailable
                                              ? AppTheme.successColor
                                              : AppTheme.textHint,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        expert.isAvailable ? 'Available' : 'Busy',
                                        style: TextStyle(
                                          color: expert.isAvailable
                                              ? AppTheme.successColor
                                              : AppTheme.textHint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Bio
                        if (expert.bio != null && expert.bio!.isNotEmpty) ...[
                          Text(
                            'About',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            expert.bio!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        // Languages
                        Row(
                          children: [
                            const Icon(Icons.language, color: AppTheme.textSecondary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Speaks: ${expert.language}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Recent reviews
                        Text(
                          'Recent Reviews',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        if (state.recentReviews.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'No reviews yet',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textHint,
                                ),
                              ),
                            ),
                          )
                        else
                          ...state.recentReviews.map((review) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      AvatarWidget(
                                        avatarUrl: review.reviewerAvatar,
                                        name: review.reviewerName,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              review.reviewerName,
                                              style: Theme.of(context).textTheme.titleSmall,
                                            ),
                                            RatingStars(rating: review.rating, size: 14),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (review.comment != null && review.comment!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      review.comment!,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: BlocBuilder<ExpertBloc, ExpertState>(
        builder: (context, state) {
          if (state is ExpertDetailLoaded) {
            final expert = state.expert;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceColor,
                border: Border(
                  top: BorderSide(color: AppTheme.dividerColor),
                ),
              ),
              child: SafeArea(
                child: ElevatedButton(
                  onPressed: expert.isAvailable
                      ? () => context.push('/outgoing-call?expertId=${expert.id}&expertName=${expert.name}')
                      : null,
                  child: Text(expert.isAvailable ? 'Start Call' : 'Currently Unavailable'),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}