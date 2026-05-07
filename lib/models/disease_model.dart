class DiseaseModel {
  final int? id;
  final String nameEn;
  final String nameUr;
  final List<String> symptoms;
  final List<String> symptomsUr;
  final String treatmentEn;
  final String treatmentUr;
  final String homeRemedyEn;
  final String homeRemedyUr;
  final String severity;

  DiseaseModel({
    this.id,
    required this.nameEn,
    required this.nameUr,
    required this.symptoms,
    required this.symptomsUr,
    required this.treatmentEn,
    required this.treatmentUr,
    required this.homeRemedyEn,
    required this.homeRemedyUr,
    required this.severity,
  });

  factory DiseaseModel.fromMap(Map<String, dynamic> map) {
    return DiseaseModel(
      id: map['id'],
      nameEn: map['name_en'],
      nameUr: map['name_ur'],
      symptoms: map['symptoms'].toString().split(','),
      symptomsUr: map['symptoms_ur'].toString().split('،'),
      treatmentEn: map['treatment_en'],
      treatmentUr: map['treatment_ur'],
      homeRemedyEn: map['home_remedy_en'],
      homeRemedyUr: map['home_remedy_ur'],
      severity: map['severity'],
    );
  }
}