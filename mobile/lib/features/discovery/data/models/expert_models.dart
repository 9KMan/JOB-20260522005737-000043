class ExpertResult {
  final bool isSuccess;
  final String? message;
  final List<ExpertModel>? experts;
  final int? totalCount;
  final ExpertModel? expert;
  final List<ReviewSummaryModel>? recentReviews;
  final String? roomId;
  final String? expertId;
  final String? expertName;

  ExpertResult({
    required this.isSuccess,
    this.message,
    this.experts,
    this.totalCount,
    this.expert,
    this.recentReviews,
    this.roomId,
    this.expertId,
    this.expertName,
  });
}

class ExpertModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? bio;
  final String category;
  final String language;
  final double pricePerMinute;
  final double rating;
  final int totalReviews;
  final bool isOnline;
  final bool isBusy;
  final String? voiceVerificationUrl;
  final bool isApproved;
  final DateTime? createdAt;

  ExpertModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.bio,
    required this.category,
    required this.language,
    required this.pricePerMinute,
    required this.rating,
    required this.totalReviews,
    this.isOnline = false,
    this.isBusy = false,
    this.voiceVerificationUrl,
    this.isApproved = false,
    this.createdAt,
  });

  factory ExpertModel.fromJson(Map<String, dynamic> json) {
    return ExpertModel(
      id: json['id'] ?? json['expertId'] ?? '',
      name: json['name'] ?? '',
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      bio: json['bio'],
      category: json['category'] ?? '',
      language: json['language'] ?? 'English',
      pricePerMinute: (json['pricePerMinute'] ?? json['price_per_minute'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? json['total_reviews'] ?? 0,
      isOnline: json['isOnline'] ?? json['is_online'] ?? false,
      isBusy: json['isBusy'] ?? json['is_busy'] ?? false,
      voiceVerificationUrl: json['voiceVerificationUrl'] ?? json['voice_verification_url'],
      isApproved: json['isApproved'] ?? json['is_approved'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'category': category,
      'language': language,
      'pricePerMinute': pricePerMinute,
      'rating': rating,
      'totalReviews': totalReviews,
      'isOnline': isOnline,
      'isBusy': isBusy,
      'voiceVerificationUrl': voiceVerificationUrl,
      'isApproved': isApproved,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  bool get isAvailable => isOnline && !isBusy;
}

class ReviewSummaryModel {
  final String id;
  final String callId;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerAvatar;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  ReviewSummaryModel({
    required this.id,
    required this.callId,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerAvatar,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewSummaryModel.fromJson(Map<String, dynamic> json) {
    return ReviewSummaryModel(
      id: json['id'] ?? '',
      callId: json['callId'] ?? json['call_id'] ?? '',
      reviewerId: json['reviewerId'] ?? json['reviewer_id'] ?? '',
      reviewerName: json['reviewerName'] ?? json['reviewer_name'] ?? 'Anonymous',
      reviewerAvatar: json['reviewerAvatar'] ?? json['reviewer_avatar'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }
}