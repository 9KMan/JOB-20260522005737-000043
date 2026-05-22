import 'package:equatable/equatable.dart';
import '../data/models/expert_models.dart';

abstract class ExpertState extends Equatable {
  const ExpertState();

  @override
  List<Object?> get props => [];
}

class ExpertInitial extends ExpertState {
  const ExpertInitial();
}

class ExpertLoading extends ExpertState {
  const ExpertLoading();
}

class ExpertsLoaded extends ExpertState {
  final List<ExpertModel> experts;
  final int totalCount;
  final int currentPage;
  final bool hasMore;

  const ExpertsLoaded({
    required this.experts,
    required this.totalCount,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [experts, totalCount, currentPage, hasMore];
}

class ExpertDetailLoaded extends ExpertState {
  final ExpertModel expert;
  final List<ReviewSummaryModel> recentReviews;

  const ExpertDetailLoaded({
    required this.expert,
    required this.recentReviews,
  });

  @override
  List<Object?> get props => [expert, recentReviews];
}

class Matching extends ExpertState {
  final String? category;
  final String? language;

  const Matching({this.category, this.language});

  @override
  List<Object?> get props => [category, language];
}

class MatchFound extends ExpertState {
  final String roomId;
  final String expertId;
  final String expertName;

  const MatchFound({
    required this.roomId,
    required this.expertId,
    required this.expertName,
  });

  @override
  List<Object?> get props => [roomId, expertId, expertName];
}

class MatchError extends ExpertState {
  final String message;

  const MatchError(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpertError extends ExpertState {
  final String message;

  const ExpertError(this.message);

  @override
  List<Object?> get props => [message];
}