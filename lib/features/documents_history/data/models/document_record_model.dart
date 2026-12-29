import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';

class DocumentRecordModel extends DocumentRecord {
  const DocumentRecordModel({
    required super.id,
    required super.documentType,
    required super.projectName,
    required super.ownerName,
    required super.requestingEntity,
    required super.createdAt,
    required super.pdfPath,
    required super.payloadJson,
  });

  factory DocumentRecordModel.fromEntity(DocumentRecord record) {
    return DocumentRecordModel(
      id: record.id,
      documentType: record.documentType,
      projectName: record.projectName,
      ownerName: record.ownerName,
      requestingEntity: record.requestingEntity,
      createdAt: record.createdAt,
      pdfPath: record.pdfPath,
      payloadJson: record.payloadJson,
    );
  }

  factory DocumentRecordModel.fromMap(Map<String, dynamic> map) {
    return DocumentRecordModel(
      id: map['id'] as String,
      documentType: map['document_type'] as String,
      projectName: map['project_name'] as String,
      ownerName: map['owner_name'] as String,
      requestingEntity: map['requesting_entity'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      pdfPath: map['pdf_path'] as String,
      payloadJson: map['payload_json'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'document_type': documentType,
        'project_name': projectName,
        'owner_name': ownerName,
        'requesting_entity': requestingEntity,
        'created_at': createdAt.toIso8601String(),
        'pdf_path': pdfPath,
        'payload_json': payloadJson,
      };
}

