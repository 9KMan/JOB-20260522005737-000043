import '../../../../core/network/api_client.dart';
import 'models/expert_models.dart';

class ExpertRepository {
  final ApiClient _apiClient;

  ExpertRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<ExpertResult> getExperts({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? language,
    double? minPrice,
    double? maxPrice,
    double? minRating,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
      };

      if (category != null) queryParams['category'] = category;
      if (language != null) queryParams['language'] = language;
      if (minPrice != null) queryParams['minPrice'] = minPrice;
      if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
      if (minRating != null) queryParams['minRating'] = minRating;

      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/v1/experts',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final expertsList = (data['experts'] ?? data['data'] ?? [])
            .map((e) => ExpertModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return ExpertResult(
          isSuccess: true,
          experts: expertsList,
          totalCount: data['totalCount'] ?? data['total_count'] ?? expertsList.length,
        );
      }

      return ExpertResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load experts',
      );
    } catch (e) {
      return ExpertResult(isSuccess: false, message: e.toString());
    }
  }

  Future<ExpertResult> getExpertDetail(String expertId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/v1/experts/$expertId',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final expert = ExpertModel.fromJson(data['expert'] ?? data);
        final reviewsList = (data['recentReviews'] ?? data['recent_reviews'] ?? [])
            .map((e) => ReviewSummaryModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return ExpertResult(
          isSuccess: true,
          expert: expert,
          recentReviews: reviewsList,
        );
      }

      return ExpertResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load expert details',
      );
    } catch (e) {
      return ExpertResult(isSuccess: false, message: e.toString());
    }
  }

  Future<ExpertResult> randomMatch({String? category, String? language}) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/match/random',
        data: {
          if (category != null) 'category': category,
          if (language != null) 'language': language,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        return ExpertResult(
          isSuccess: true,
          roomId: data['roomId'] ?? data['room_id'],
          expertId: data['expertId'] ?? data['expert_id'],
          expertName: data['expertName'] ?? data['expert_name'],
        );
      }

      return ExpertResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'No experts available',
      );
    } catch (e) {
      return ExpertResult(isSuccess: false, message: e.toString());
    }
  }

  Future<void> cancelMatch() async {
    try {
      await _apiClient.delete<Map<String, dynamic>>('/api/v1/match/cancel');
    } catch (_) {}
  }

  Future<ExpertResult> updateAvailability({
    required String status,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/v1/experts/availability',
        data: {'status': status},
      );

      if (response.statusCode == 200) {
        return ExpertResult(isSuccess: true);
      }

      return ExpertResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to update availability',
      );
    } catch (e) {
      return ExpertResult(isSuccess: false, message: e.toString());
    }
  }
}