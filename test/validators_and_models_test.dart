import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/core/utils/arabic_formatters.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';

void main() {
  group('AppValidators', () {
    test('rejects empty required fields with Arabic message', () {
      expect(AppValidators.requiredField('', 'اسم المشروع'), isNotNull);
      expect(AppValidators.requiredField('   ', 'اسم المشروع'), isNotNull);
      expect(AppValidators.requiredField('برج النيل', 'اسم المشروع'), isNull);
    });

    test('validates positive numeric fields and rejects negative values', () {
      expect(
        AppValidators.optionalPositiveNumber('', fieldLabel: 'GPM'),
        isNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('1000', fieldLabel: 'GPM'),
        isNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('10.5', fieldLabel: 'Bar'),
        isNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('١٢٥٠', fieldLabel: 'GPM'),
        isNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('-50', fieldLabel: 'GPM'),
        isNotNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('0', fieldLabel: 'GPM'),
        isNotNull,
      );
      expect(
        AppValidators.optionalPositiveNumber('abc', fieldLabel: 'GPM'),
        isNotNull,
      );
    });

    test('validates optional 14-digit national ID and phone number', () {
      expect(AppValidators.optionalNationalId(''), isNull);
      expect(AppValidators.optionalNationalId('28201160103052'), isNull);
      expect(AppValidators.optionalNationalId('12345'), isNotNull);
      expect(AppValidators.optionalNationalId('2820116010305A'), isNotNull);

      expect(AppValidators.optionalPhoneNumber(''), isNull);
      expect(AppValidators.optionalPhoneNumber('01203666634'), isNull);
      expect(AppValidators.optionalPhoneNumber('+201203666634'), isNull);
      expect(AppValidators.optionalPhoneNumber('123'), isNotNull);
    });
  });

  group('PumpComponent & Capacity Mapping', () {
    test('creates 6 fixed components in the exact required order', () {
      final list = PumpComponent.createDefaultSix();
      expect(list.length, 6);
      expect(
        list.map((e) => e.type).toList(),
        const [
          PumpComponentType.electricPump,
          PumpComponentType.electricMotor,
          PumpComponentType.electricControlPanel,
          PumpComponentType.dieselPump,
          PumpComponentType.dieselEngine,
          PumpComponentType.dieselControlPanel,
        ],
      );
    });

    test('formats capacities strictly per component role', () {
      const ePump = PumpComponent(
        type: PumpComponentType.electricPump,
        flowRateGpm: '750',
        pressureBar: '8.5',
      );
      expect(ePump.formattedCapacity(), '750 GPM / 8.5 Bar');
      expect(ePump.formattedCapacity(multiline: true), '750 GPM\n8.5 Bar');

      const eMotor = PumpComponent(
        type: PumpComponentType.electricMotor,
        powerHp: '125',
      );
      expect(eMotor.formattedCapacity(), '125 HP');

      const ePanelEmpty = PumpComponent(
        type: PumpComponentType.electricControlPanel,
      );
      expect(ePanelEmpty.formattedCapacity(), '');

      const dPanelFilled = PumpComponent(
        type: PumpComponentType.dieselControlPanel,
        controlPanelCapacity: '12V DC',
      );
      expect(dPanelFilled.formattedCapacity(), '12V DC');
    });

    test('FirePumpRequest JSON serialization round-trip preserves all data', () {
      final request = FirePumpRequest(
        id: 'req-1',
        projectName: 'مشروع مول العاصمة',
        projectAddress: 'العاصمة الإدارية الجديدة',
        ownerName: 'شركة التطوير',
        requestingEntity: 'THEHAMMER',
        consultantReportInfo: 'تقرير 55/2026',
        requiredFlowGpm: '500',
        requiredPressureBar: '7',
        components: const [
          PumpComponent(
            type: PumpComponentType.electricPump,
            brand: 'Grundfos',
            model: 'NK 80-200',
            countryOfOrigin: 'الدنمارك',
            serialNumber: 'SN-101',
            flowRateGpm: '500',
            pressureBar: '7',
          ),
        ],
        applicant: ApplicantInfo.initialDefaults,
      );

      final decoded = FirePumpRequest.fromJson(request.toJson());
      expect(decoded.projectName, request.projectName);
      expect(decoded.components.length, 6);
      expect(decoded.components.first.brand, 'Grundfos');
      expect(decoded.applicant, ApplicantInfo.initialDefaults);
    });

    test('ArabicFormatters preserves Arabic characters and sanitizes invalid filename chars', () {
      expect(
        ArabicFormatters.sanitizeFileName('  مشروع مستشفى بنها الجامعي  '),
        'مشروع مستشفى بنها الجامعي',
      );
      expect(
        ArabicFormatters.sanitizeFileName('برج / النيل: 2026*'),
        'برج النيل 2026',
      );
      expect(
        ArabicFormatters.sanitizeFileName('   '),
        ArabicFormatters.fallbackPdfBaseName,
      );
    });
  });
}

