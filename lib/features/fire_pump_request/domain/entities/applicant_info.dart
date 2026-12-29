import 'package:equatable/equatable.dart';

class ApplicantInfo extends Equatable {
  const ApplicantInfo({
    required this.representativeName,
    required this.nationalId,
    required this.phoneNumber,
    this.companyName = '',
  });

  /// Initial editable defaults extracted from the original Word template.
  static const ApplicantInfo initialDefaults = ApplicantInfo(
    representativeName: 'أحمد حمدي محمد عثمان',
    nationalId: '28201160103052',
    phoneNumber: '01203666634',
    companyName: '',
  );

  final String representativeName;
  final String nationalId;
  final String phoneNumber;
  final String companyName;

  ApplicantInfo copyWith({
    String? representativeName,
    String? nationalId,
    String? phoneNumber,
    String? companyName,
  }) {
    return ApplicantInfo(
      representativeName: representativeName ?? this.representativeName,
      nationalId: nationalId ?? this.nationalId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      companyName: companyName ?? this.companyName,
    );
  }

  Map<String, dynamic> toJson() => {
        'representativeName': representativeName,
        'nationalId': nationalId,
        'phoneNumber': phoneNumber,
        'companyName': companyName,
      };

  factory ApplicantInfo.fromJson(Map<String, dynamic> json) {
    return ApplicantInfo(
      representativeName: json['representativeName'] as String? ?? '',
      nationalId: json['nationalId'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
        representativeName,
        nationalId,
        phoneNumber,
        companyName,
      ];
}

