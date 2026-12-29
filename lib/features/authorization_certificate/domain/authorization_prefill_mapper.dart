import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';

/// Builds a prefilled [AuthorizationCertificate] from a saved
/// [FirePumpRequest] for the same project, so the project name and pump
/// data do not have to be retyped.
///
/// Only the project name and pumps description are carried over. The
/// project number stays empty (the fire-pump request has none), and the
/// authorized person / company / commercial register / ID image keep
/// their template defaults here so the form cubit can merge the settings
/// defaults on top (see `AuthorizationFormCubit.initializeDefaults`,
/// which only applies settings while those fields are untouched).
class AuthorizationPrefillMapper {
  AuthorizationPrefillMapper._();

  static AuthorizationCertificate fromFirePumpRequest(
    FirePumpRequest request, {
    String? id,
  }) {
    return AuthorizationCertificate(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      projectName: request.projectName.trim(),
      pumpsDescription: describePumps(request),
    );
  }

  /// One line per component under its pump-system heading, e.g.
  /// `مجموعة المضخة الكهربائية:` then
  /// `- المضخة: Patterson – موديل ABC – سيريال 123 – أمريكا – 1000 GPM / 10 Bar`.
  /// Short lines keep the mixed Arabic/English text readable in the PDF.
  ///
  /// Empty fields and fully-empty components are skipped. When no
  /// component has any data, falls back to the required capacity if the
  /// request has one, otherwise returns an empty string.
  static String describePumps(FirePumpRequest request) {
    final lines = <String>[
      _describeSystem(
        title: 'مجموعة المضخة الكهربائية',
        components: request.components.where((c) => c.type.isElectric),
      ),
      _describeSystem(
        title: 'مجموعة مضخة الديزل',
        components: request.components.where((c) => !c.type.isElectric),
      ),
    ].where((line) => line.isNotEmpty).toList();

    if (lines.isNotEmpty) return lines.join('\n');

    final required = <String>[
      if (request.requiredFlowGpm.trim().isNotEmpty)
        '${request.requiredFlowGpm.trim()} GPM',
      if (request.requiredPressureBar.trim().isNotEmpty)
        '${request.requiredPressureBar.trim()} Bar',
    ];
    if (required.isEmpty) return '';
    return 'مجموعة مضخات حريق بقدرة مطلوبة ${required.join(' / ')}';
  }

  static String _describeSystem({
    required String title,
    required Iterable<PumpComponent> components,
  }) {
    final parts = components
        .map(_describeComponent)
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    return '$title:\n${parts.map((part) => '- $part').join('\n')}';
  }

  static String _describeComponent(PumpComponent component) {
    final details = <String>[
      if (component.brand.trim().isNotEmpty) component.brand.trim(),
      if (component.model.trim().isNotEmpty) 'موديل ${component.model.trim()}',
      if (component.serialNumber.trim().isNotEmpty)
        'سيريال ${component.serialNumber.trim()}',
      if (component.countryOfOrigin.trim().isNotEmpty)
        component.countryOfOrigin.trim(),
      if (component.formattedCapacity().isNotEmpty)
        component.formattedCapacity(),
    ];
    if (details.isEmpty) return '';
    return '${component.type.templateRowLabel}: ${details.join(' – ')}';
  }
}
