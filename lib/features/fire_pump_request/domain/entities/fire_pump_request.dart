import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';

class FirePumpRequest extends Equatable {
  FirePumpRequest({
    required this.id,
    this.projectName = '',
    this.projectAddress = '',
    this.ownerName = '',
    this.requestingEntity = '',
    this.consultantReportInfo = '',
    this.requiredFlowGpm = '',
    this.requiredPressureBar = '',
    List<PumpComponent>? components,
    this.applicant = ApplicantInfo.initialDefaults,
    DateTime? createdAt,
  })  : components = List.unmodifiable(
          _normalizeComponents(components),
        ),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String projectName;
  final String projectAddress;
  final String ownerName;
  final String requestingEntity;
  final String consultantReportInfo;
  final String requiredFlowGpm;
  final String requiredPressureBar;
  final List<PumpComponent> components;
  final ApplicantInfo applicant;
  final DateTime createdAt;

  static List<PumpComponent> _normalizeComponents(List<PumpComponent>? input) {
    final defaults = PumpComponent.createDefaultSix();
    if (input == null || input.isEmpty) return defaults;
    final byType = {for (final c in input) c.type: c};
    return [
      for (final d in defaults) byType[d.type] ?? d,
    ];
  }

  FirePumpRequest copyWith({
    String? id,
    String? projectName,
    String? projectAddress,
    String? ownerName,
    String? requestingEntity,
    String? consultantReportInfo,
    String? requiredFlowGpm,
    String? requiredPressureBar,
    List<PumpComponent>? components,
    ApplicantInfo? applicant,
    DateTime? createdAt,
  }) {
    return FirePumpRequest(
      id: id ?? this.id,
      projectName: projectName ?? this.projectName,
      projectAddress: projectAddress ?? this.projectAddress,
      ownerName: ownerName ?? this.ownerName,
      requestingEntity: requestingEntity ?? this.requestingEntity,
      consultantReportInfo: consultantReportInfo ?? this.consultantReportInfo,
      requiredFlowGpm: requiredFlowGpm ?? this.requiredFlowGpm,
      requiredPressureBar: requiredPressureBar ?? this.requiredPressureBar,
      components: components ?? this.components,
      applicant: applicant ?? this.applicant,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectName': projectName,
        'projectAddress': projectAddress,
        'ownerName': ownerName,
        'requestingEntity': requestingEntity,
        'consultantReportInfo': consultantReportInfo,
        'requiredFlowGpm': requiredFlowGpm,
        'requiredPressureBar': requiredPressureBar,
        'components': components.map((c) => c.toJson()).toList(),
        'applicant': applicant.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory FirePumpRequest.fromJson(Map<String, dynamic> json) {
    final rawComponents = json['components'] as List<dynamic>? ?? const [];
    final parsedComponents = rawComponents
        .whereType<Map<String, dynamic>>()
        .map(PumpComponent.fromJson)
        .toList();

    final rawApplicant = json['applicant'];
    final applicant = rawApplicant is Map<String, dynamic>
        ? ApplicantInfo.fromJson(rawApplicant)
        : ApplicantInfo.initialDefaults;

    return FirePumpRequest(
      id: json['id'] as String? ?? '',
      projectName: json['projectName'] as String? ?? '',
      projectAddress: json['projectAddress'] as String? ?? '',
      ownerName: json['ownerName'] as String? ?? '',
      requestingEntity: json['requestingEntity'] as String? ?? '',
      consultantReportInfo: json['consultantReportInfo'] as String? ?? '',
      requiredFlowGpm: json['requiredFlowGpm'] as String? ?? '',
      requiredPressureBar: json['requiredPressureBar'] as String? ?? '',
      components: parsedComponents,
      applicant: applicant,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        projectName,
        projectAddress,
        ownerName,
        requestingEntity,
        consultantReportInfo,
        requiredFlowGpm,
        requiredPressureBar,
        components,
        applicant,
        createdAt,
      ];
}

