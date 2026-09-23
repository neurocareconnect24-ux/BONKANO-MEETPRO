class CopilotReportItem {
  final int id;
  final int? doctorId;
  final String title;
  final String specialty;
  final String reportText;
  final String formattedDate;
  final String? patientName;

  CopilotReportItem({
    required this.id,
    this.doctorId,
    required this.title,
    required this.specialty,
    required this.reportText,
    required this.formattedDate,
    this.patientName,
  });

  factory CopilotReportItem.fromJson(Map<String, dynamic> json) {
    return CopilotReportItem(
      id: json['id'],
      doctorId: json['doctor_id'],
      title: json['title'] ?? 'Compte-rendu',
      specialty: json['specialty'] ?? '',
      reportText: json['report_text'] ?? '',
      formattedDate: json['formatted_date'] ?? '',
      patientName: json['patient_name'],
    );
  }
}
