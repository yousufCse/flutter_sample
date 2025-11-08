class UploadItem {
  final String id;
  final String filePath;
  String status; // pending, uploading, uploaded, error
  double progress;
  String? error;

  UploadItem({
    required this.id,
    required this.filePath,
    this.status = 'pending',
    this.progress = 0.0,
    this.error,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'status': status,
      'progress': progress,
      'error': error,
    };
  }

  factory UploadItem.fromJson(Map<String, dynamic> json) {
    return UploadItem(
      id: json['id'],
      filePath: json['filePath'],
      status: json['status'],
      progress: json['progress'] ?? 0.0,
      error: json['error'],
    );
  }
}
