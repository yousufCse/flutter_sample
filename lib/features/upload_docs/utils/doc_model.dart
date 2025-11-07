import 'dart:convert';

enum DocumentStatus { pending, uploading, uploaded, failed }

class Document {
  final String id;
  final String status;
  final String filePath;

  Document({required this.id, required this.status, required this.filePath});

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'filePath': filePath,
    };
  }

  factory Document.fromMap(Map<String, dynamic> map) {
    return Document(
      id: map['id'],
      status: map['status'],
      filePath: map['filePath'],
    );
  }

  factory Document.fromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);

    return Document(
      id: json['id'],
      status: json['status'],
      filePath: json['filePath'],
    );
  }
}
