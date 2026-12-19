class ScanState {
  final bool isModelLoaded;
  final bool isAnalyzing;
  final bool isSaving;
  final String? imagePath;
  final Map<String, double>? results;
  final String? error;
  final String? infoMessage;

  const ScanState({
    this.isModelLoaded = false,
    this.isAnalyzing = false,
    this.isSaving = false,
    this.imagePath,
    this.results,
    this.error,
    this.infoMessage,
  });

  ScanState copyWith({
    bool? isModelLoaded,
    bool? isAnalyzing,
    bool? isSaving,
    String? imagePath,
    Map<String, double>? results,
    String? error,
    String? infoMessage,
    bool clearResults = false,
    bool clearMessage = false,
  }) {
    return ScanState(
      isModelLoaded: isModelLoaded ?? this.isModelLoaded,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isSaving: isSaving ?? this.isSaving,
      imagePath: imagePath ?? this.imagePath,
      results: clearResults ? null : (results ?? this.results),
      error: clearMessage ? null : (error ?? this.error),
      infoMessage: clearMessage ? null : (infoMessage ?? this.infoMessage),
    );
  }
}