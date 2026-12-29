import 'dart:typed_data';

/// Contract for generating official PDF documents from strongly typed payloads.
///
/// Additional document templates (e.g. Pump Authorization Certificate) can
/// implement this abstraction without coupling UI or storage to a specific PDF engine.
abstract class DocumentGenerator<T> {
  Future<Uint8List> generatePdf(T data);
}

