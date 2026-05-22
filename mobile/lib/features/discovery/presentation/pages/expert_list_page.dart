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

class ExpertListPage extends StatefulWidget {
  const ExpertListPage({super.key});

  @override
  State<ExpertListPage> createState() => _ExpertListPageState();
}

class _ExpertListPageState extends State<ExpertListPage> {
  final _scrollController = ScrollController();
  String? _selectedCategory;
  String? _selectedLanguage;
  double? _minRating;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ExpertBloc>().add(const LoadExpertsEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<ExpertBloc>().state;
      if (state is ExpertsLoaded && state.hasMore) {
        context.read<ExpertBloc>().add(LoadExpertsEvent(
          page: state.currentPage + 1,
          category: _selectedCategory,
          language: _selectedLanguage,
          minRating: _minRating,
        ));
      }
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _FilterSheet(
        selectedCategory: _selectedCategory,
        selectedLanguage: _selectedLanguage,
        minRating: _minRating,
        onApply: (category, language, rating) {
          setState(() {
            _selectedCategory = category;
            _selectedLanguage = language;
            _minRating = rating;
          });
          context.read<ExpertBloc>().add(UpdateFiltersEvent(
            category: category,
            language: language,
            minRating: rating,
          ));
        },
        onClear: () {
          setState(() {
            _selectedCategory = null;
            _selectedLanguage = null;
            _minRating = null;
          });
          context.read<ExpertBloc>().add(const ClearFiltersEvent());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Experts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ExpertBloc>().add(const RefreshExpertsEvent()),
          ),
        ],
      ),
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
                    onPressed: () => context.read<ExpertBloc>().add(const RefreshExpertsEvent()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ExpertsLoaded) {
            if (state.experts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_off, size: 64, color: AppTheme.textHint),
                    const SizedBox(height: 16),
                    Text(
                      'No experts found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try adjusting your filters',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ExpertBloc>().add(const RefreshExpertsEvent());
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: state.experts.length + (state.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == state.experts.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: LoadingIndicator(size: 32),
                    );
                  }

                  final expert = state.experts[index];
                  return _ExpertCard(
                    expert: expert,
                    onTap: () => context.push('/experts/${expert.id}'),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ExpertCard extends StatelessWidget {
  final dynamic expert;
  final VoidCallback onTap;

  const _ExpertCard({required this.expert, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              AvatarWidget(
                avatarUrl: expert.avatarUrl,
                name: expert.name,
                size: 60,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            expert.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: expert.isAvailable
                                ? AppTheme.successColor.withOpacity(0.2)
                                : AppTheme.textHint.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            expert.isAvailable ? 'Online' : 'Offline',
                            style: TextStyle(
                              fontSize: 12,
                              color: expert.isAvailable
                                  ? AppTheme.successColor
                                  : AppTheme.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expert.category,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingStars(rating: expert.rating, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${expert.rating.toStringAsFixed(1)} (${expert.totalReviews})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Text(
                          '${AppConstants.currencySymbol}${expert.pricePerMinute.toStringAsFixed(0)}/min',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  final String? selectedCategory;
  final String? selectedLanguage;
  final double? minRating;
  final Function(String?, String?, double?) onApply;
  final VoidCallback onClear;

  const _FilterSheet({
    this.selectedCategory,
    this.selectedLanguage,
    this.minRating,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _category;
  String? _language;
  double? _rating;

  @override
  void initState() {
    super.initState();
    _category = widget.selectedCategory;
    _language = widget.selectedLanguage;
    _rating = widget.minRating;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () {
                  widget.onClear();
                  Navigator.pop(context);
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Category', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.expertCategories.map((cat) {
              final isSelected = _category == cat;
              return FilterChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _category = selected ? cat : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Language', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.supportedLanguages.map((lang) {
              final isSelected = _language == lang;
              return FilterChip(
                label: Text(lang),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _language = selected ? lang : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Minimum Rating', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              final rating = index + 1;
              return IconButton(
                icon: Icon(
                  _rating != null && rating <= _rating!
                      ? Icons.star
                      : Icons.star_border,
                  color: AppTheme.warningColor,
                ),
                onPressed: () {
                  setState(() {
                    _rating = rating.toDouble();
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(_category, _language, _rating);
                Navigator.pop(context);
              },
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}