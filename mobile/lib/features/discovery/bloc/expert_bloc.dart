import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/expert_repository.dart';
import 'expert_event.dart';
import 'expert_state.dart';

class ExpertBloc extends Bloc<ExpertEvent, ExpertState> {
  final ExpertRepository _expertRepository;

  String? _currentCategory;
  String? _currentLanguage;
  double? _currentMinPrice;
  double? _currentMaxPrice;
  double? _currentMinRating;

  ExpertBloc({required ExpertRepository expertRepository})
      : _expertRepository = expertRepository,
        super(const ExpertInitial()) {
    on<LoadExpertsEvent>(_onLoadExperts);
    on<RefreshExpertsEvent>(_onRefreshExperts);
    on<LoadExpertDetailEvent>(_onLoadExpertDetail);
    on<StartRandomMatchEvent>(_onStartRandomMatch);
    on<CancelMatchEvent>(_onCancelMatch);
    on<UpdateFiltersEvent>(_onUpdateFilters);
    on<ClearFiltersEvent>(_onClearFilters);
  }

  Future<void> _onLoadExperts(LoadExpertsEvent event, Emitter<ExpertState> emit) async {
    if (event.page == 1) {
      emit(const ExpertLoading());
    }

    try {
      final result = await _expertRepository.getExperts(
        page: event.page,
        pageSize: event.pageSize,
        category: event.category ?? _currentCategory,
        language: event.language ?? _currentLanguage,
        minPrice: event.minPrice ?? _currentMinPrice,
        maxPrice: event.maxPrice ?? _currentMaxPrice,
        minRating: event.minRating ?? _currentMinRating,
      );

      if (result.isSuccess && result.experts != null) {
        final currentExperts = event.page > 1 && state is ExpertsLoaded
            ? (state as ExpertsLoaded).experts
            : <dynamic>[];
        
        emit(ExpertsLoaded(
          experts: result.experts!,
          totalCount: result.totalCount ?? 0,
          currentPage: event.page,
          hasMore: result.experts!.length >= event.pageSize,
        ));
      } else {
        emit(ExpertError(result.message ?? 'Failed to load experts'));
      }
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onRefreshExperts(RefreshExpertsEvent event, Emitter<ExpertState> emit) async {
    add(const LoadExpertsEvent(page: 1));
  }

  Future<void> _onLoadExpertDetail(LoadExpertDetailEvent event, Emitter<ExpertState> emit) async {
    emit(const ExpertLoading());

    try {
      final result = await _expertRepository.getExpertDetail(event.expertId);

      if (result.isSuccess && result.expert != null) {
        emit(ExpertDetailLoaded(
          expert: result.expert!,
          recentReviews: result.recentReviews ?? [],
        ));
      } else {
        emit(ExpertError(result.message ?? 'Failed to load expert details'));
      }
    } catch (e) {
      emit(ExpertError(e.toString()));
    }
  }

  Future<void> _onStartRandomMatch(StartRandomMatchEvent event, Emitter<ExpertState> emit) async {
    emit(Matching(category: event.category, language: event.language));

    try {
      final result = await _expertRepository.randomMatch(
        category: event.category,
        language: event.language,
      );

      if (result.isSuccess && result.roomId != null) {
        emit(MatchFound(
          roomId: result.roomId!,
          expertId: result.expertId ?? '',
          expertName: result.expertName ?? 'Expert',
        ));
      } else {
        emit(MatchError(result.message ?? 'No experts available'));
      }
    } catch (e) {
      emit(MatchError(e.toString()));
    }
  }

  Future<void> _onCancelMatch(CancelMatchEvent event, Emitter<ExpertState> emit) async {
    try {
      await _expertRepository.cancelMatch();
    } catch (_) {}
    emit(const ExpertInitial());
  }

  Future<void> _onUpdateFilters(UpdateFiltersEvent event, Emitter<ExpertState> emit) async {
    _currentCategory = event.category ?? _currentCategory;
    _currentLanguage = event.language ?? _currentLanguage;
    _currentMinPrice = event.minPrice ?? _currentMinPrice;
    _currentMaxPrice = event.maxPrice ?? _currentMaxPrice;
    _currentMinRating = event.minRating ?? _currentMinRating;

    add(const LoadExpertsEvent(page: 1));
  }

  Future<void> _onClearFilters(ClearFiltersEvent event, Emitter<ExpertState> emit) async {
    _currentCategory = null;
    _currentLanguage = null;
    _currentMinPrice = null;
    _currentMaxPrice = null;
    _currentMinRating = null;

    add(const LoadExpertsEvent(page: 1));
  }
}