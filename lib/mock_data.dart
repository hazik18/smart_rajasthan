// ─────────────────────────────────────────────────────────────────────────────
// CENTRALISED DUMMY DATA  +  MOCK "API" FACADE  (SMART Citizen Dashboard)
//
// Modelled on the official SMART – Service Management with Artificial
// Intelligence and Real-Time System.
// citizen manual: Services (eligible / availed), Consents, Documents,
// Notifications and Profile.
//
// When the real backend is ready you only touch THIS file — replace the bodies
// of the `fetch*()` methods with HTTP calls to smart.rajasthan.gov.in. The
// widget layer already expects these shapes.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';

// ─── RBAC ─────────────────────────────────────────────────────────────────────
// Roles recognised by the SMART platform. The Reports module is rendered through
// an access-control filter: every report declares which roles may view it, and
// the UI only shows reports allowed for the *current* role. Today the citizen
// app logs in as `UserRole.citizen`; officer/admin portals can reuse the same
// report registry by switching `MockApi.currentRole`.
enum UserRole { citizen, officer, admin }

extension UserRoleLabel on UserRole {
  String get en => switch (this) {
        UserRole.citizen => 'Citizen',
        UserRole.officer => 'Department Officer',
        UserRole.admin => 'Administrator',
      };
  String get hi => switch (this) {
        UserRole.citizen => 'नागरिक',
        UserRole.officer => 'विभाग अधिकारी',
        UserRole.admin => 'प्रशासक',
      };
}

// A single report definition. Pure data (no Flutter types) so this file stays
// framework-free; the UI maps `category` → icon/colour.
class ReportDef {
  const ReportDef({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.descEn,
    required this.descHi,
    required this.category,
    required this.period,
    required this.roles,
  });

  final String id;
  final String titleEn;
  final String titleHi;
  final String descEn;
  final String descHi;
  final String category; // benefits | consent | services | documents | activity
  final String period;
  final Set<UserRole> roles;
}

class MockApi {
  MockApi._();
  static final MockApi instance = MockApi._();

  // Active role for this session. The citizen app always runs as `citizen`;
  // changing this re-scopes which reports the Reports module surfaces (RBAC).
  UserRole currentRole = UserRole.citizen;

  Future<void> _net() => Future.delayed(const Duration(milliseconds: 400));

  // ── CITIZEN PROFILE ──────────────────────────────────────────────────────────
  final Map<String, String> profile = const {
    'fullEn': 'Ayush Kumar', 'fullHi': 'आयुष कुमार',
    'fatherEn': 'Surendra Kumar', 'fatherHi': 'सुरेन्द्र कुमार',
    'motherEn': 'Sarla Devi', 'motherHi': 'सरला देवी',
    'genderEn': 'Male', 'genderHi': 'पुरुष',
    'mobile': '+91 XXXXXXX4037',
    'janAadhaar': 'XXXX-XXXX-7835',
    'janMember': 'XXXXXXXX4955',
    'district': 'Jaipur',
    'sso': 'ayush.kumar@rajsso',
  };

  String get displayName => profile['fullEn']!;

  // ── ELIGIBLE SERVICES (auto life-event services — consent can be provided) ────
  // Canonical SMART service catalog: auto add/delete of family-card members on
  // birth/demise across Jan Aadhaar, PDS (Ration) and RGHS.
  final List<Map<String, String>> eligibleServices = const [
    {'name': 'Auto Addition of New Member in Jan Aadhaar Family Card (Newborn)', 'nameHi': 'जन आधार परिवार कार्ड में नए सदस्य (नवजात) का स्वतः जोड़ना', 'type': 'Auto Life-Event Service', 'dept': 'Planning (DoIT&C), Rajasthan', 'amount': '—'},
    {'name': 'Add New Member (Newborn) in PDS (Ration)', 'nameHi': 'पीडीएस (राशन) में नया सदस्य (नवजात) जोड़ना', 'type': 'Auto Life-Event Service', 'dept': 'Food & Civil Supplies', 'amount': '—'},
    {'name': 'Auto Deletion of Member in Jan Aadhaar Family Card (After Demise)', 'nameHi': 'मृत्यु उपरांत जन आधार परिवार कार्ड से सदस्य का स्वतः विलोपन', 'type': 'Auto Life-Event Service', 'dept': 'Planning (DoIT&C), Rajasthan', 'amount': '—'},
    {'name': 'Auto Deletion of Member from PDS (Ration) after Demise', 'nameHi': 'मृत्यु उपरांत पीडीएस (राशन) से सदस्य का विलोपन', 'type': 'Auto Life-Event Service', 'dept': 'Food & Civil Supplies', 'amount': '—'},
    {'name': 'Auto Addition of New Member in RGHS Family Card (Newborn)', 'nameHi': 'आरजीएचएस परिवार कार्ड में नए सदस्य (नवजात) का स्वतः जोड़ना', 'type': 'Auto Life-Event Service', 'dept': 'Finance (RGHS), Rajasthan', 'amount': '—'},
    {'name': 'Auto Deletion of Member from RGHS Family Card (After Demise)', 'nameHi': 'मृत्यु उपरांत आरजीएचएस परिवार कार्ड से सदस्य का विलोपन', 'type': 'Auto Life-Event Service', 'dept': 'Finance (RGHS), Rajasthan', 'amount': '—'},
  ];

  // ── AVAILED SERVICES & BENEFITS ──────────────────────────────────────────────
  final List<Map<String, String>> availedServices = const [
    {'name': 'Lado Protsahan Yojna', 'nameHi': 'लाडो प्रोत्साहन योजना', 'type': 'Savings Bond', 'dept': 'Medical & Health', 'amount': '₹2,00,000', 'date': '15 Mar 2026'},
    {'name': 'Janani Suraksha Yojana', 'nameHi': 'जननी सुरक्षा योजना', 'type': 'Cash Benefit (DBT)', 'dept': 'Medical & Health', 'amount': '₹1,400', 'date': '28 Feb 2026'},
    {'name': 'Mukhyamantri Rajshri Yojana', 'nameHi': 'मुख्यमंत्री राजश्री योजना', 'type': 'Cash Benefit (DBT)', 'dept': 'Woman & Child Development', 'amount': '₹11,000', 'date': '12 Feb 2026'},
    {'name': 'Palanhaar Yojana', 'nameHi': 'पालनहार योजना', 'type': 'Monthly Pension', 'dept': 'Social Justice & Empowerment', 'amount': '₹1,500', 'date': '01 Apr 2026'},
    {'name': 'Annapurna Food Packet Yojana', 'nameHi': 'अन्नपूर्णा फूड पैकेट योजना', 'type': 'In-kind Benefit', 'dept': 'Food & Civil Supplies', 'amount': 'Food Kit', 'date': '05 Apr 2026'},
    {'name': 'Indira Gandhi Smartphone Yojana', 'nameHi': 'इंदिरा गांधी स्मार्टफोन योजना', 'type': 'In-kind Benefit', 'dept': 'DoIT&C, Rajasthan', 'amount': 'Smartphone', 'date': '20 Jan 2026'},
    {'name': 'Mukhyamantri Chiranjeevi Swasthya Bima', 'nameHi': 'मुख्यमंत्री चिरंजीवी स्वास्थ्य बीमा', 'type': 'Health Insurance', 'dept': 'Medical & Health', 'amount': '₹25,00,000', 'date': '10 Jan 2026'},
  ];

  // ── CONSENTS SUBMITTED ───────────────────────────────────────────────────────
  final List<Map<String, String>> consents = const [
    {'service': 'Lado Protsahan Yojna', 'serviceHi': 'लाडो प्रोत्साहन योजना', 'date': '01 Mar 2026', 'status': 'Approved'},
    {'service': 'Janani Suraksha Yojana', 'serviceHi': 'जननी सुरक्षा योजना', 'date': '20 Feb 2026', 'status': 'Approved'},
    {'service': 'Mukhyamantri Rajshri Yojana', 'serviceHi': 'मुख्यमंत्री राजश्री योजना', 'date': '10 Feb 2026', 'status': 'Processing'},
    {'service': 'Palanhaar Yojana', 'serviceHi': 'पालनहार योजना', 'date': '02 Apr 2026', 'status': 'Approved'},
    {'service': 'Mukhyamantri Chiranjeevi Swasthya Bima', 'serviceHi': 'मुख्यमंत्री चिरंजीवी स्वास्थ्य बीमा', 'date': '08 Jan 2026', 'status': 'Approved'},
    {'service': 'Indira Gandhi Smartphone Yojana', 'serviceHi': 'इंदिरा गांधी स्मार्टफोन योजना', 'date': '18 Jan 2026', 'status': 'Processing'},
    {'service': 'Income Certificate', 'serviceHi': 'आय प्रमाण पत्र', 'date': '12 Jun 2026', 'status': 'Submitted'},
  ];

  // ── DOCUMENTS (for availed services) ─────────────────────────────────────────
  final List<Map<String, String>> documents = const [
    {'name': 'Domicile Certificate', 'nameHi': 'मूल निवास प्रमाण पत्र', 'dept': 'Revenue Department', 'date': 'Jan 2025'},
    {'name': 'Jan Aadhaar e-Card', 'nameHi': 'जन आधार ई-कार्ड', 'dept': 'DoIT&C, Rajasthan', 'date': 'Mar 2024'},
    {'name': 'Lado Protsahan Sanction Order', 'nameHi': 'लाडो प्रोत्साहन स्वीकृति आदेश', 'dept': 'Medical & Health', 'date': 'Nov 2025'},
    {'name': 'Income Certificate', 'nameHi': 'आय प्रमाण पत्र', 'dept': 'Revenue Department', 'date': 'Dec 2025'},
    {'name': 'Caste Certificate', 'nameHi': 'जाति प्रमाण पत्र', 'dept': 'Revenue Department', 'date': 'Oct 2025'},
    {'name': 'Chiranjeevi Health Card', 'nameHi': 'चिरंजीवी स्वास्थ्य कार्ड', 'dept': 'Medical & Health', 'date': 'Jan 2026'},
    {'name': 'Ration Card (Annapurna)', 'nameHi': 'राशन कार्ड (अन्नपूर्णा)', 'dept': 'Food & Civil Supplies', 'date': 'Apr 2026'},
    {'name': 'Rajshri Sanction Order', 'nameHi': 'राजश्री स्वीकृति आदेश', 'dept': 'Woman & Child Development', 'date': 'Feb 2026'},
  ];

  // ── NOTIFICATIONS ────────────────────────────────────────────────────────────
  final List<Map<String, String>> notifications = const [
    {'msg': 'Your consent for Lado Protsahan Yojna has been recorded successfully.', 'msgHi': 'लाडो प्रोत्साहन योजना के लिए आपकी सहमति सफलतापूर्वक दर्ज की गई है।', 'date': '23 Jun 2026, 9:15 AM', 'mobile': 'XXXXXXX4037'},
    {'msg': '₹1,400 credited under Janani Suraksha Yojana to account ****4521.', 'msgHi': 'जननी सुरक्षा योजना के तहत ₹1,400 खाता ****4521 में जमा।', 'date': '28 Feb 2026, 11:00 AM', 'mobile': 'XXXXXXX4037'},
    {'msg': 'You are eligible for Mukhyamantri Rajshri Yojana. Provide consent to avail.', 'msgHi': 'आप मुख्यमंत्री राजश्री योजना के लिए पात्र हैं। लाभ हेतु सहमति दें।', 'date': '10 Feb 2026, 3:00 PM', 'mobile': 'XXXXXXX4037'},
    {'msg': 'Domicile Certificate is ready in View Documents.', 'msgHi': 'मूल निवास प्रमाण पत्र View Documents में उपलब्ध है।', 'date': '08 Jan 2026', 'mobile': 'XXXXXXX4037'},
    {'msg': 'Smartphone distribution camp scheduled at Phulera on 28 Jun 2026. Carry your Jan Aadhaar.', 'msgHi': '28 जून 2026 को फुलेरा में स्मार्टफोन वितरण शिविर। जन आधार साथ लाएं।', 'date': '22 Jun 2026, 6:30 PM', 'mobile': 'XXXXXXX4037'},
    {'msg': 'Chiranjeevi Swasthya Bima policy activated for your family.', 'msgHi': 'आपके परिवार हेतु चिरंजीवी स्वास्थ्य बीमा पॉलिसी सक्रिय।', 'date': '10 Jan 2026, 10:20 AM', 'mobile': 'XXXXXXX4037'},
    {'msg': 'Annapurna food packet collected from Fair Price Shop, Ward 5.', 'msgHi': 'अन्नपूर्णा फूड पैकेट उचित मूल्य दुकान, वार्ड 5 से प्राप्त।', 'date': '05 Apr 2026, 12:10 PM', 'mobile': 'XXXXXXX4037'},
    {'msg': 'Income Certificate request submitted. Expected processing time: 7 days.', 'msgHi': 'आय प्रमाण पत्र अनुरोध जमा। अनुमानित प्रोसेसिंग समय: 7 दिन।', 'date': '12 Jun 2026, 2:45 PM', 'mobile': 'XXXXXXX4037'},
  ];

  // ── REPORTS REGISTRY (RBAC-aware) ────────────────────────────────────────────
  // Each report tags the roles permitted to view it. Citizens see only their own
  // personal reports; officer/admin-scoped reports are registered here too but
  // are filtered out for the citizen session by `reportsForRole`.
  final List<ReportDef> reports = const [
    ReportDef(
      id: 'benefits',
      titleEn: 'Benefits Disbursement Statement',
      titleHi: 'लाभ संवितरण विवरण',
      descEn: 'Consolidated statement of every scheme benefit credited to you (DBT, bonds, in-kind).',
      descHi: 'आपको जमा की गई प्रत्येक योजना लाभ (डीबीटी, बॉन्ड, वस्तु-रूप) का समेकित विवरण।',
      category: 'benefits',
      period: 'FY 2025–26',
      roles: {UserRole.citizen, UserRole.officer, UserRole.admin},
    ),
    ReportDef(
      id: 'consent',
      titleEn: 'Consent History Report',
      titleHi: 'सहमति इतिहास रिपोर्ट',
      descEn: 'Every consent you submitted with its current approval status and date.',
      descHi: 'आपके द्वारा प्रस्तुत प्रत्येक सहमति, उसकी वर्तमान स्वीकृति स्थिति एवं तिथि सहित।',
      category: 'consent',
      period: 'Last 12 months',
      roles: {UserRole.citizen, UserRole.officer, UserRole.admin},
    ),
    ReportDef(
      id: 'services',
      titleEn: 'Services Eligibility & Availment Summary',
      titleHi: 'सेवा पात्रता एवं प्राप्ति सारांश',
      descEn: 'Snapshot of services you are eligible for versus services already availed.',
      descHi: 'आप जिन सेवाओं के पात्र हैं बनाम पहले से प्राप्त सेवाओं का संक्षिप्त विवरण।',
      category: 'services',
      period: 'As on date',
      roles: {UserRole.citizen, UserRole.officer, UserRole.admin},
    ),
    ReportDef(
      id: 'documents',
      titleEn: 'Document Issuance Report',
      titleHi: 'दस्तावेज़ जारी रिपोर्ट',
      descEn: 'List of certificates and documents issued to you across departments.',
      descHi: 'विभिन्न विभागों द्वारा आपको जारी प्रमाण पत्रों एवं दस्तावेज़ों की सूची।',
      category: 'documents',
      period: 'All time',
      roles: {UserRole.citizen, UserRole.officer, UserRole.admin},
    ),
    ReportDef(
      id: 'activity',
      titleEn: 'Account Activity Log',
      titleHi: 'खाता गतिविधि लॉग',
      descEn: 'Chronological log of notifications and actions recorded on your account.',
      descHi: 'आपके खाते पर दर्ज सूचनाओं एवं कार्यों का कालानुक्रमिक लॉग।',
      category: 'activity',
      period: 'Last 90 days',
      roles: {UserRole.citizen, UserRole.officer, UserRole.admin},
    ),
  ];

  // RBAC entry point — only reports whose `roles` include the active role.
  List<ReportDef> reportsForRole([UserRole? role]) {
    final r = role ?? currentRole;
    return reports.where((rep) => rep.roles.contains(r)).toList();
  }

  // Headline metric shown on each report card. Pure-Dart, derived from the same
  // canonical lists the rest of the app uses, so it stays in sync automatically.
  String reportMetricEn(String id) => switch (id) {
        'benefits' => '₹${_fmtIndian(totalBenefitValue)} disbursed',
        'consent' => '$consentCount consents • $approvedConsentCount approved',
        'services' => '$availedCount availed • $eligibleCount eligible',
        'documents' => '${documents.length} documents issued',
        'activity' => '${notifications.length} log entries',
        _ => '',
      };

  String reportMetricHi(String id) => switch (id) {
        'benefits' => '₹${_fmtIndian(totalBenefitValue)} संवितरित',
        'consent' => '$consentCount सहमति • $approvedConsentCount स्वीकृत',
        'services' => '$availedCount प्राप्त • $eligibleCount पात्र',
        'documents' => '${documents.length} दस्तावेज़ जारी',
        'activity' => '$notificationCount लॉग प्रविष्टियाँ',
        _ => '',
      };

  // Sum of every ₹ amount across availed benefits (ignores in-kind entries).
  int get totalBenefitValue {
    var total = 0;
    for (final s in availedServices) {
      final amt = s['amount'] ?? '';
      if (!amt.contains('₹')) continue;
      final digits = amt.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isNotEmpty) total += int.parse(digits);
    }
    return total;
  }

  int get approvedConsentCount => consents.where((c) => c['status'] == 'Approved').length;
  int get notificationCount => notifications.length;

  // Indian-grouping formatter: 2713900 → "27,13,900".
  static String _fmtIndian(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$last3';
  }

  // ── DASHBOARD COUNTS ─────────────────────────────────────────────────────────
  int get eligibleCount => eligibleServices.length;
  int get availedCount => availedServices.length;
  int get consentCount => consents.length;

  // ── ASYNC SEAMS (swap bodies for real HTTP later) ────────────────────────────
  Future<List<Map<String, String>>> fetchEligible() async { await _net(); return eligibleServices; }
  Future<List<Map<String, String>>> fetchAvailed() async { await _net(); return availedServices; }
  Future<List<Map<String, String>>> fetchConsents() async { await _net(); return consents; }
  Future<List<Map<String, String>>> fetchDocuments() async { await _net(); return documents; }
  Future<List<Map<String, String>>> fetchNotifications() async { await _net(); return notifications; }
  Future<Map<String, String>> fetchProfile() async { await _net(); return profile; }
}
