import '../../domain/entities/history.dart';

class HistoryState {
  final bool isLoading;
  final List<History> histories;
  final String? error;

  const HistoryState({
    this.isLoading = true,
    this.histories = const [],
    this.error,
  });

  HistoryState copyWith({
    bool? isLoading,
    List<History>? histories,
    String? error,
    bool clearError = false,
  }) {
    return HistoryState(
      isLoading: isLoading ?? this.isLoading,
      histories: histories ?? this.histories,
      error: clearError ? null : (error ?? this.error),
    );
  }
}