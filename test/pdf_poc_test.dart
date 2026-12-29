import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';

void main() {
  test('PDF generator handles empty, filled, and long-text requests', () async {
    final generator = FirePumpPdfGenerator();

    // 1. Empty optional fields
    final emptyBytes = await generator.generatePdf(
      FirePumpRequest(
        id: 'poc-empty',
        projectName: 'مشروع تجريبي',
        projectAddress: 'القاهرة',
      ),
    );
    expect(emptyBytes.length, greaterThan(5000));

    // 2. Fully filled mixed Arabic/English + long project name
    final filledRequest = FirePumpRequest(
      id: 'poc-filled',
      projectName:
          'مشروع مجمع الأبراج الإدارية والتجارية المتكامل - المرحلة الأولى والثانية Tower A & B بالمنطقة الاستثمارية',
      projectAddress:
          'التجمع الخامس - محور التسعين الشمالي - قطعة رقم 45 بجوار المنطقة التكنولوجية، القاهرة الجديدة',
      ownerName: 'شركة النيل للتطوير العقاري والاستثمار',
      requestingEntity: 'شركة المطرقة للأعمال الهندسية (THEHAMMER)',
      consultantReportInfo: 'مكتب الاستشارات الهندسية رقم 142/2026',
      requiredFlowGpm: '1000',
      requiredPressureBar: '10.5',
      components: const [
        PumpComponent(
          type: PumpComponentType.electricPump,
          brand: 'Patterson',
          model: '8x6 MI-15',
          countryOfOrigin: 'أمريكا',
          serialNumber: 'PAT-EL-2026-001',
          flowRateGpm: '1000',
          pressureBar: '10.5',
        ),
        PumpComponent(
          type: PumpComponentType.electricMotor,
          brand: 'WEG',
          model: 'W22-315S/M',
          countryOfOrigin: 'البرازيل',
          serialNumber: 'WEG-MTR-99881',
          powerHp: '150',
        ),
        PumpComponent(
          type: PumpComponentType.electricControlPanel,
          brand: 'Tornatech',
          model: 'GPA-400V',
          countryOfOrigin: 'كندا',
          serialNumber: 'TRN-ECP-4410',
          controlPanelCapacity: '',
        ),
        PumpComponent(
          type: PumpComponentType.dieselPump,
          brand: 'Patterson',
          model: '8x6 MI-15D',
          countryOfOrigin: 'أمريكا',
          serialNumber: 'PAT-DS-2026-002',
          flowRateGpm: '1000',
          pressureBar: '10.5',
        ),
        PumpComponent(
          type: PumpComponentType.dieselEngine,
          brand: 'Clarke',
          model: 'JU6H-UFAD58',
          countryOfOrigin: 'إنجلترا',
          serialNumber: 'CLK-ENG-77320',
          powerHp: '183',
        ),
        PumpComponent(
          type: PumpComponentType.dieselControlPanel,
          brand: 'Tornatech',
          model: 'GPD-12V',
          countryOfOrigin: 'كندا',
          serialNumber: 'TRN-DCP-4411',
          controlPanelCapacity: '12V DC',
        ),
      ],
      applicant: ApplicantInfo.initialDefaults,
    );

    final filledBytes = await generator.generatePdf(filledRequest);
    expect(filledBytes.length, greaterThan(5000));

    final outDir = Directory(
      r'C:\Users\User\.gemini\antigravity\brain\88d8c897-72e8-4616-9ce0-bbca5565d7fd\scratch',
    );
    if (await outDir.exists()) {
      await File('${outDir.path}/poc_long_filled.pdf').writeAsBytes(filledBytes);
    }
  });
}
