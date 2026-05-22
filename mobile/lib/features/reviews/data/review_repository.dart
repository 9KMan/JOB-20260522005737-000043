import '../../../../core/network/api_client.dart';
import '../bloc/review_bloc.dart';

class ReviewResult {
  final bool isSuccess;
  final String? message;
  final ReviewModel? review;
  final List<ReviewModel>? reviews;
  final int? totalCount;
  final double? averageRating;

  ReviewResult({
    required this.isSuccess,
    this.message,
    this.review,
    this.reviews,
    this.totalCount,
    this.averageRating,
  });
}

class ReviewRepository {
  final ApiClient _apiClient;

  ReviewRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<ReviewResult> getExpertReviews({
    required String expertId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/v1/experts/$expertId/reviews',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final reviewsList = (data['reviews'] ?? [])
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return ReviewResult(
          isSuccess: true,
          reviews: reviewsList,
          totalCount: data['totalCount'] ?? data['total_count'] ?? reviewsList.length,
          averageRating: (data['averageRating'] ?? data['average_rating'] ?? 0).toDouble(),
        );
      }

      return ReviewResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load reviews',
      );
    } catch (e) {
      return ReviewResult(isSuccess: false, message: e.toString());
    }
  }

  Future<ReviewResult> submitReview({
    required String callId,
    required String expertId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/reviews',
        data: {
          'callId': callId,
          'expertId': expertId,
          'rating': rating,
          'comment': comment,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        return ReviewResult(
          isSuccess: true,
          review: ReviewModel.fromJson(data['review'] ?? data),
        );
      }

      return ReviewResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to submit review',
      );
    } catch (e) {
      return ReviewResult(isSuccess: false, message: e.toString());
    }
  }
}