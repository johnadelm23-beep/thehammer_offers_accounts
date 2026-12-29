import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';

/// A previously saved project, merged across every saved document that
/// mentions it (most recent non-empty value wins per field).
class ProjectSuggestion extends Equatable {
  const ProjectSuggestion({
    required this.name,
    this.address = '',
    this.ownerName = '',
    this.requestingEntity = '',
    this.consultantReportInfo = '',
    this.projectNumber = '',
  });

  final String name;
  final String address;
  final String ownerName;
  final String requestingEntity;
  final String consultantReportInfo;

  /// Only known when the project appeared in a saved authorization.
  final String projectNumber;

  ProjectSuggestion mergedWith(ProjectSuggestion newer) {
    String pick(String a, String b) => a.trim().isNotEmpty ? a : b;
    return ProjectSuggestion(
      name: pick(newer.name, name),
      address: pick(newer.address, address),
      ownerName: pick(newer.ownerName, ownerName),
      requestingEntity: pick(newer.requestingEntity, requestingEntity),
      consultantReportInfo: pick(
        newer.consultantReportInfo,
        consultantReportInfo,
      ),
      projectNumber: pick(newer.projectNumber, projectNumber),
    );
  }

  @override
  List<Object?> get props => [
    name,
    address,
    ownerName,
    requestingEntity,
    consultantReportInfo,
    projectNumber,
  ];
}

/// Autocomplete suggestions derived from saved document history payloads.
///
/// Built purely from [DocumentRecord]s, so no database schema change is
/// needed: whatever John already saved becomes the suggestion source.
/// Corrupt or unknown payloads are skipped silently.
class DocumentSuggestions extends Equatable {
  const DocumentSuggestions({
    this.projects = const [],
    this.owners = const [],
    this.requestingEntities = const [],
    this.brands = const [],
    this.modelsByBrand = const {},
    this.allModels = const [],
  });

  static const DocumentSuggestions empty = DocumentSuggestions();

  /// Distinct projects, most recently used first.
  final List<ProjectSuggestion> projects;

  /// Distinct project owners (fire-pump requests only), recent first.
  final List<String> owners;

  /// Distinct requesting entities (fire-pump requests only), recent first.
  final List<String> requestingEntities;

  /// Distinct component brands, recent first.
  final List<String> brands;

  /// Models grouped by normalized brand name, recent first per brand.
  final Map<String, List<String>> modelsByBrand;

  /// Every distinct model regardless of brand, recent first.
  final List<String> allModels;

  bool get isEmpty =>
      projects.isEmpty &&
      owners.isEmpty &&
      requestingEntities.isEmpty &&
      brands.isEmpty &&
      allModels.isEmpty;

  factory DocumentSuggestions.fromRecords(
    List<DocumentRecord> records, {
    int limit = 50,
  }) {
    final sorted = [...records]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final projectsByKey = <String, ProjectSuggestion>{};
    final projectOrder = <String>[];
    final owners = <String>[];
    final entities = <String>[];
    final brands = <String>[];
    final modelsByBrand = <String, List<String>>{};
    final allModels = <String>[];

    void addProject(ProjectSuggestion suggestion) {
      final key = normalize(suggestion.name);
      if (key.isEmpty) return;
      final existing = projectsByKey[key];
      if (existing == null) {
        if (projectOrder.length >= limit) return;
        projectsByKey[key] = suggestion;
        projectOrder.add(key);
      } else {
        // Records are newest-first, so what we already have is newer;
        // only fill its gaps from this older record.
        projectsByKey[key] = suggestion.mergedWith(existing);
      }
    }

    for (final record in sorted) {
      final request = record.decodeFirePumpRequest();
      if (request != null) {
        addProject(
          ProjectSuggestion(
            name: request.projectName.trim(),
            address: request.projectAddress.trim(),
            ownerName: request.ownerName.trim(),
            requestingEntity: request.requestingEntity.trim(),
            consultantReportInfo: request.consultantReportInfo.trim(),
          ),
        );
        _addDistinct(owners, request.ownerName, limit);
        _addDistinct(entities, request.requestingEntity, limit);
        for (final component in request.components) {
          final brand = component.brand.trim();
          final model = component.model.trim();
          _addDistinct(brands, brand, limit);
          _addDistinct(allModels, model, limit);
          if (brand.isNotEmpty && model.isNotEmpty) {
            final models = modelsByBrand.putIfAbsent(
              normalize(brand),
              () => <String>[],
            );
            _addDistinct(models, model, limit);
          }
        }
        continue;
      }

      final certificate = record.decodeAuthorizationCertificate();
      if (certificate != null) {
        addProject(
          ProjectSuggestion(
            name: certificate.projectName.trim(),
            projectNumber: certificate.projectNumber.trim(),
          ),
        );
        continue;
      }

      final offer = record.decodePriceOffer();
      if (offer != null) {
        addProject(ProjectSuggestion(name: offer.project.trim()));
      }
      // Unknown/corrupt payloads contribute nothing.
    }

    return DocumentSuggestions(
      projects: [for (final key in projectOrder) projectsByKey[key]!],
      owners: owners,
      requestingEntities: entities,
      brands: brands,
      modelsByBrand: modelsByBrand,
      allModels: allModels,
    );
  }

  /// Projects whose name contains [query] (normalized), prefix matches
  /// first, then most recent. The exact current value is excluded so the
  /// dropdown closes once a suggestion has been picked.
  List<ProjectSuggestion> projectsMatching(String query, {int limit = 6}) {
    final q = normalize(query);
    if (q.isEmpty) return const [];
    final prefix = <ProjectSuggestion>[];
    final contains = <ProjectSuggestion>[];
    for (final project in projects) {
      final key = normalize(project.name);
      if (key == q) continue;
      if (key.startsWith(q)) {
        prefix.add(project);
      } else if (key.contains(q)) {
        contains.add(project);
      }
    }
    return [...prefix, ...contains].take(limit).toList();
  }

  /// Values from [values] matching [query], same rules as [projectsMatching].
  List<String> valuesMatching(
    List<String> values,
    String query, {
    int limit = 6,
  }) {
    final q = normalize(query);
    if (q.isEmpty) return const [];
    final prefix = <String>[];
    final contains = <String>[];
    for (final value in values) {
      final key = normalize(value);
      if (key == q) continue;
      if (key.startsWith(q)) {
        prefix.add(value);
      } else if (key.contains(q)) {
        contains.add(value);
      }
    }
    return [...prefix, ...contains].take(limit).toList();
  }

  /// Model suggestions for the brand currently typed in a component card.
  /// Falls back to every known model when the brand is empty or unknown.
  List<String> modelsMatching({
    required String brand,
    required String query,
    int limit = 6,
  }) {
    final brandModels = modelsByBrand[normalize(brand)];
    return valuesMatching(
      (brandModels == null || brandModels.isEmpty) ? allModels : brandModels,
      query,
      limit: limit,
    );
  }

  /// Case/whitespace-insensitive comparison key. Also folds common Arabic
  /// letter variants so «مستشفى» still matches «مستشفي» while typing.
  static String normalize(String value) {
    var v = value.trim().toLowerCase();
    v = v.replaceAll(RegExp(r'\s+'), ' ');
    v = v
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('إ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('آ', 'ا');
    return v;
  }

  static void _addDistinct(List<String> list, String raw, int limit) {
    final value = raw.trim();
    if (value.isEmpty || list.length >= limit) return;
    final key = normalize(value);
    if (list.any((e) => normalize(e) == key)) return;
    list.add(value);
  }

  @override
  List<Object?> get props => [
    projects,
    owners,
    requestingEntities,
    brands,
    modelsByBrand,
    allModels,
  ];
}
