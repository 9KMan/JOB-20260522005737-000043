import 'package:equatable/equatable.dart';

abstract class ExpertEvent extends Equatable {
  const ExpertEvent();

  @override
  List<Object?> get props => [];
}

class LoadExpertsEvent extends ExpertEvent {
  final int page;
  final int pageSize;
  final String? category;
  final String? language;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;

  const LoadExpertsEvent({
    this.page = 1,
    this.pageSize = 20,
    this.category,
    this.language,
    this.minPrice,
    this.maxPrice,
    this.minRating,
  });

  @override
  List<Object?> get props => [page, pageSize, category, language, minPrice, maxPrice, minRating];
}

class RefreshExpertsEvent extends ExpertEvent {
  const RefreshExpertsEvent();
}

class LoadExpertDetailEvent extends ExpertEvent {
  final String expertId;

  const LoadExpertDetailEvent(this.expertId);

  @override
  List<Object?> get props => [expertId];
}

class StartRandomMatchEvent extends ExpertEvent {
  final String? category;
  final String? language;

  const StartRandomMatchEvent({this.category, this.language});

  @override
  List<Object?> get props => [category, language];
}

class CancelMatchEvent extends ExpertEvent {
  const CancelMatchEvent();
}

class UpdateFiltersEvent extends ExpertEvent {
  final String? category;
  final String? language;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;

  const UpdateFiltersEvent({
    this.category,
    this.language,
    this.minPrice,
    this.maxPrice,
    this.minRating,
  });

  @override
  List<Object?> get props => [category, language, minPrice, maxPrice, minRating];
}

class ClearFiltersEvent extends ExpertEvent {
  const ClearFiltersEvent();
}