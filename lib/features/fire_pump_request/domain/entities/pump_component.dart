import 'package:equatable/equatable.dart';

enum PumpComponentType {
  electricPump,
  electricMotor,
  electricControlPanel,
  dieselPump,
  dieselEngine,
  dieselControlPanel,
}

extension PumpComponentTypeX on PumpComponentType {
  /// Exact label as written in the original Word template table.
  String get templateRowLabel => switch (this) {
        PumpComponentType.electricPump => 'المضخة',
        PumpComponentType.electricMotor => 'الموتور الكهربائي',
        PumpComponentType.electricControlPanel => 'لوحة التحكم',
        PumpComponentType.dieselPump => 'المضخة',
        PumpComponentType.dieselEngine => 'محرك الديزل',
        PumpComponentType.dieselControlPanel => 'لوحة التحكم',
      };

  /// Clear Arabic label used in the app form UI to distinguish Electric vs Diesel.
  String get uiLabel => switch (this) {
        PumpComponentType.electricPump => 'المضخة الكهربائية',
        PumpComponentType.electricMotor => 'الموتور الكهربائي',
        PumpComponentType.electricControlPanel => 'لوحة التحكم الكهربائية',
        PumpComponentType.dieselPump => 'مضخة الديزل',
        PumpComponentType.dieselEngine => 'محرك الديزل',
        PumpComponentType.dieselControlPanel => 'لوحة تحكم الديزل',
      };

  bool get isElectric => switch (this) {
        PumpComponentType.electricPump ||
        PumpComponentType.electricMotor ||
        PumpComponentType.electricControlPanel =>
          true,
        _ => false,
      };

  bool get isPump =>
      this == PumpComponentType.electricPump ||
      this == PumpComponentType.dieselPump;

  bool get isMotorOrEngine =>
      this == PumpComponentType.electricMotor ||
      this == PumpComponentType.dieselEngine;

  bool get isControlPanel =>
      this == PumpComponentType.electricControlPanel ||
      this == PumpComponentType.dieselControlPanel;
}

class PumpComponent extends Equatable {
  const PumpComponent({
    required this.type,
    this.brand = '',
    this.model = '',
    this.countryOfOrigin = '',
    this.serialNumber = '',
    this.flowRateGpm = '',
    this.pressureBar = '',
    this.powerHp = '',
    this.controlPanelCapacity = '',
  });

  final PumpComponentType type;
  final String brand;
  final String model;
  final String countryOfOrigin;
  final String serialNumber;
  final String flowRateGpm;
  final String pressureBar;
  final String powerHp;
  final String controlPanelCapacity;

  /// Formats capacity strictly according to the technical capacity mapping:
  /// - Electric/Diesel Pump: GPM + Bar
  /// - Electric Motor / Diesel Engine: HP
  /// - Control Panels: Optional / blank unless provided
  String formattedCapacity({bool multiline = false}) {
    if (type.isPump) {
      final gpm = flowRateGpm.trim();
      final bar = pressureBar.trim();
      final parts = <String>[
        if (gpm.isNotEmpty) '$gpm GPM',
        if (bar.isNotEmpty) '$bar Bar',
      ];
      return parts.join(multiline ? '\n' : ' / ');
    }
    if (type.isMotorOrEngine) {
      final hp = powerHp.trim();
      return hp.isEmpty ? '' : '$hp HP';
    }
    return controlPanelCapacity.trim();
  }

  PumpComponent copyWith({
    PumpComponentType? type,
    String? brand,
    String? model,
    String? countryOfOrigin,
    String? serialNumber,
    String? flowRateGpm,
    String? pressureBar,
    String? powerHp,
    String? controlPanelCapacity,
  }) {
    return PumpComponent(
      type: type ?? this.type,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      serialNumber: serialNumber ?? this.serialNumber,
      flowRateGpm: flowRateGpm ?? this.flowRateGpm,
      pressureBar: pressureBar ?? this.pressureBar,
      powerHp: powerHp ?? this.powerHp,
      controlPanelCapacity: controlPanelCapacity ?? this.controlPanelCapacity,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'brand': brand,
        'model': model,
        'countryOfOrigin': countryOfOrigin,
        'serialNumber': serialNumber,
        'flowRateGpm': flowRateGpm,
        'pressureBar': pressureBar,
        'powerHp': powerHp,
        'controlPanelCapacity': controlPanelCapacity,
      };

  factory PumpComponent.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? '';
    final type = PumpComponentType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => PumpComponentType.electricPump,
    );
    return PumpComponent(
      type: type,
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      countryOfOrigin: json['countryOfOrigin'] as String? ?? '',
      serialNumber: json['serialNumber'] as String? ?? '',
      flowRateGpm: json['flowRateGpm'] as String? ?? '',
      pressureBar: json['pressureBar'] as String? ?? '',
      powerHp: json['powerHp'] as String? ?? '',
      controlPanelCapacity: json['controlPanelCapacity'] as String? ?? '',
    );
  }

  static List<PumpComponent> createDefaultSix() => const [
        PumpComponent(type: PumpComponentType.electricPump),
        PumpComponent(type: PumpComponentType.electricMotor),
        PumpComponent(type: PumpComponentType.electricControlPanel),
        PumpComponent(type: PumpComponentType.dieselPump),
        PumpComponent(type: PumpComponentType.dieselEngine),
        PumpComponent(type: PumpComponentType.dieselControlPanel),
      ];

  @override
  List<Object?> get props => [
        type,
        brand,
        model,
        countryOfOrigin,
        serialNumber,
        flowRateGpm,
        pressureBar,
        powerHp,
        controlPanelCapacity,
      ];
}

