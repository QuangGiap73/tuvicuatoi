import 'package:flutter/foundation.dart';

import '../domain/pt_analysis.dart';
import '../domain/pt_error.dart';
import '../domain/pt_request.dart';

enum PtAnalysisStatus { idle, loading, ready, failed }

/// Kết quả phân tích ngôi nhà đang hiển thị. Khi đang tính lại vẫn giữ kết quả
/// cũ ([analysis]) để màn hình không nhấp nháy; lỗi thì bỏ kết quả cũ vì nó
/// không còn ứng với số đo hiện tại.
@immutable
class PtAnalysisState {
  const PtAnalysisState({
    this.status = PtAnalysisStatus.idle,
    this.analysis,
    this.request,
    this.error,
  });

  final PtAnalysisStatus status;
  final PtAnalysis? analysis;

  /// Thông số đã dùng cho [analysis] (hoặc đang gửi khi đang tải).
  final PtAnalyzeRequest? request;
  final PtException? error;

  bool get isLoading => status == PtAnalysisStatus.loading;
  bool get hasError => status == PtAnalysisStatus.failed;
}
