import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/review_repository.dart';

// Events
abstract class ReviewEvent extends Equatable {
  const ReviewEvent();
  @override
  List<Object?> get props => [];
}

class LoadReviewsEvent extends ReviewEvent {
  final String expertId;
  final int page;
  final int pageSize;

  const LoadReviewsEvent({
    required this.expertId,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [expertId, page, pageSize];
}

class SubmitReviewEvent extends ReviewEvent {
  final String callId;
  final String expertId;
  final int rating;
  final String? comment;

  const SubmitReviewEvent({
    required this.callId,
    required this.expertId,
    required this.rating,
    this.comment,
  });

  @override
  List<Object?> get props => [callId, expertId, rating, comment];
}

// States
abstract class ReviewState extends Equatable {
  const ReviewState();
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {
  const ReviewInitial();
}

class ReviewLoading extends ReviewState {
  const ReviewLoading();
}

class ReviewsLoaded extends ReviewState {
  final List<ReviewModel> reviews;
  final int totalCount;
  final int currentPage;
  final bool hasMore;

  const ReviewsLoaded({
    required this.reviews,
    required this.totalCount,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [reviews, totalCount, currentPage, hasMore];
}

class ReviewSubmitted extends ReviewState {
  final ReviewModel review;

  const ReviewSubmitted(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewError extends ReviewState {
  final String message;

  const ReviewError(this.message);

  @override
  List<Object?> get props => [message];
}

// Review Model
class ReviewModel {
  final String id;
  final String callId;
  final String expertId;
  final String? expertName;
  final String reviewerId;
  final String? reviewerName;
  final String? reviewerAvatar;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.callId,
    required this.expertId,
    this.expertName,
    required this.reviewerId,
    this.reviewerName,
    this.reviewerAvatar,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      callId: json['callId'] ?? json['call_id'] ?? '',
      expertId: json['expertId'] ?? json['expert_id'] ?? '',
      expertName: json['expertName'] ?? json['expert_name'],
      reviewerId: json['reviewerId'] ?? json['reviewer_id'] ?? '',
      reviewerName: json['reviewerName'] ?? json['reviewer_name'],
      reviewerAvatar: json['reviewerAvatar'] ?? json['reviewer_avatar'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// BLoC
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewRepository _reviewRepository;

  ReviewBloc({required ReviewRepository reviewRepository})
      : _reviewRepository = reviewRepository,
        super(const ReviewInitial()) {
    on<LoadReviewsEvent>(_onLoadReviews);
    on<SubmitReviewEvent>(_onSubmitReview);
  }

  Future<void> _onLoadReviews(LoadReviewsEvent event, Emitter<ReviewState> emit) async {
    emit(const ReviewLoading());

    try {
      final result = await _reviewRepository.getExpertReviews(
        expertId: event.expertId,
        page: event.page,
        pageSize: event.pageSize,
      );

      if (result.isSuccess && result.reviews != null) {
        emit(ReviewsLoaded(
          reviews: result.reviews!,
          totalCount: result.totalCount ?? 0,
          currentPage: event.page,
          hasMore: result.reviews!.length >= event.pageSize,
        ));
      } else {
        emit(ReviewError(result.message ?? 'Failed to load reviews'));
      }
    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }

  Future<void> _onSubmitReview(SubmitReviewEvent event, Emitter<ReviewState> emit) async {
    emit(const ReviewLoading());

    try {
      final result = await _reviewRepository.submitReview(
        callId: event.callId,
        expertId: event.expertId,
        rating: event.rating,
        comment: event.comment,
      );

      if (result.isSuccess && result.review != null) {
        emit(ReviewSubmitted(result.review!));
      } else {
        emit(ReviewError(result.message ?? 'Failed to submit review'));
      }
    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }
}