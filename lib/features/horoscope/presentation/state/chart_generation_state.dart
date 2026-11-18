import '../../domain/chart_request.dart';
import '../../domain/chart_failure.dart';
import '../../domain/chart_result.dart';
import '../../domain/chart_save_result.dart';

enum ChartGenerationStatus { idle, generating, ready, saving, saved, error }

class ChartGenerationState {
  const ChartGenerationState({
    this.status = ChartGenerationStatus.idle,
    this.request,
    this.result,
    this.savedChartId,
    this.saveResult,
    this.errorMessage,
    this.failure,
  });

  final ChartGenerationStatus status;
  final ChartRequest? request;
  final ChartResult? result;
  final String? savedChartId;
  final ChartSaveResult? saveResult;
  final String? errorMessage;
  final ChartFailure? failure;

  bool get isGenerating => status == ChartGenerationStatus.generating;
  bool get isSaving => status == ChartGenerationStatus.saving;
  bool get isSaved => status == ChartGenerationStatus.saved;
}
