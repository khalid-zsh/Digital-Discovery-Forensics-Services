/*import 'package:path_provider/path_provider.dart';*/

class SettingsModel {
  final String adminPassword;
  final String adminEmail;
  final String unitId;
  final String termsPdfPath;
  final String mobilePdfPath;
  final String tabletPdfPath;
  final String pcMacPdfPath;
  final String smtpUsername;
  final String smtpPassword;
  final String chatDirectLink;
  final String chatVisitorName;
  final String chatVisitorEmail;
  final String calendlyUrl;
  final String intakeFormUrl;

  SettingsModel({
    required this.adminPassword,
    required this.adminEmail,
    required this.unitId,
    required this.termsPdfPath,
    this.mobilePdfPath = "assets/pdf/guidev1.pdf",
    this.tabletPdfPath = "assets/pdf/guidev2.pdf",
    this.pcMacPdfPath = "assets/pdf/guidev3.pdf",
    required this.smtpUsername,
    required this.smtpPassword,
    required this.chatDirectLink,
    required this.chatVisitorName,
    required this.chatVisitorEmail,
    required this.calendlyUrl,
    required this.intakeFormUrl,

  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      adminPassword: json['adminPassword'],
      adminEmail: json['adminEmail'],
      unitId: json['unitId'],
      termsPdfPath: json['termsPdfPath'],
      mobilePdfPath: json['mobilePdfPath'] ?? "assets/pdf/guidev1.pdf",
      tabletPdfPath: json['tabletPdfPath'] ?? "assets/pdf/guidev2.pdf",
      pcMacPdfPath: json['pcMacPdfPath'] ?? "assets/pdf/guidev3.pdf",
      smtpUsername: json['smtpUsername'],
      smtpPassword: json['smtpPassword'],
      chatDirectLink: json['chatDirectLink'] ?? 'https://tawk.to/chat/67dafcd328a175191aa7423d/1imnmn6vb',
      chatVisitorName: json['chatVisitorName'] ?? 'D D F S _ R D C U _ 0 0 0 3',
      chatVisitorEmail: json['chatVisitorEmail'] ?? 'christian@ddfs.legal',
      calendlyUrl: json['calendlyUrl'] ?? 'https://calendly.com/christian-alvarez',
      intakeFormUrl: json['intakeFormUrl'] ?? 'https://form.jotform.com/251365655121049'

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adminPassword': adminPassword,
      'adminEmail': adminEmail,
      'unitId': unitId,
      'termsPdfPath': termsPdfPath,
      'mobilePdfPath': mobilePdfPath,
      'tabletPdfPath': tabletPdfPath,
      'pcMacPdfPath': pcMacPdfPath,
      'smtpUsername': smtpUsername,
      'smtpPassword': smtpPassword,
      'chatDirectLink': chatDirectLink,
      'chatVisitorName': chatVisitorName,
      'chatVisitorEmail': chatVisitorEmail,
      'calendlyUrl': calendlyUrl,
      'intakeFormUrl': intakeFormUrl,
    };
  }

  static Future<SettingsModel> defaultSettings() async {
/*    final documentsDir = await getApplicationDocumentsDirectory();*/
    return SettingsModel(
      adminPassword: "Play4342",
      adminEmail: "christian@ddfs.legal",
      unitId: "D D F S _ R D C U _ 0 0 0 3",
      termsPdfPath: "assets/pdf/Terms_Condition.pdf",
      mobilePdfPath: "assets/pdf/guidev1.pdf",
      tabletPdfPath: "assets/pdf/guidev2.pdf",
      pcMacPdfPath: "assets/pdf/guidev3.pdf",
      smtpUsername: 'ddfs_unit@ddfs.legal',
      smtpPassword: 'buxo yamf zwzm nvsf',
      chatDirectLink: "https://tawk.to/chat/67f3ae836639ca191627d490/1io7u3cdn",
      chatVisitorName: "D D F S _ R D C U _ 0 0 0 3",
      chatVisitorEmail: "christian@ddfs.legal",
      calendlyUrl: "https://calendly.com/christian-alvarez",
      intakeFormUrl: "https://form.jotform.com/251365655121049",
    );
  }


  SettingsModel copyWith({
    String? adminPassword,
    String? adminEmail,
    String? unitId,
    String? termsPdfPath,
    String? mobilePdfPath,
    String? tabletPdfPath,
    String? pcMacPdfPath,
    String? smtpUsername,
    String? smtpPassword,
    String? chatDirectLink,
    String? chatVisitorName,
    String? chatVisitorEmail,
    String? calendlyUrl,
    String? intakeFormUrl,
  }) {
    return SettingsModel(
      adminPassword: adminPassword ?? this.adminPassword,
      adminEmail: adminEmail ?? this.adminEmail,
      unitId: unitId ?? this.unitId,
      termsPdfPath: termsPdfPath ?? this.termsPdfPath,
      mobilePdfPath: mobilePdfPath ?? this.mobilePdfPath,
      tabletPdfPath: tabletPdfPath ?? this.tabletPdfPath,
      pcMacPdfPath: pcMacPdfPath ?? this.pcMacPdfPath,
      smtpUsername: smtpUsername ?? this.smtpUsername,
      smtpPassword: smtpPassword ?? this.smtpPassword,
      chatDirectLink: chatDirectLink ?? this.chatDirectLink,
      chatVisitorName: chatVisitorName ?? this.chatVisitorName,
      chatVisitorEmail: chatVisitorEmail ?? this.chatVisitorEmail,
      calendlyUrl: calendlyUrl ?? this.calendlyUrl,
      intakeFormUrl: intakeFormUrl ?? this.intakeFormUrl,
    );
  }
}