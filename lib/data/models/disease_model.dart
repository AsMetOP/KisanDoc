class SeverityTreatment {
  final String treatment;
  final String pesticideName;
  final String dosage;
  final String frequency;
  final String costPerAcreInr;

  const SeverityTreatment({
    required this.treatment,
    required this.pesticideName,
    required this.dosage,
    required this.frequency,
    required this.costPerAcreInr,
  });
}

class DiseaseInfo {
  final String diseaseId;
  final String commonName;
  final String odiaName;
  final String hindiName;
  final String pathogenType;
  final List<String> affectedCrops;
  final String causes;
  final String symptoms;
  final SeverityTreatment mild;
  final SeverityTreatment moderate;
  final SeverityTreatment severe;
  final String organicAlternative;
  final String preventionTips;

  const DiseaseInfo({
    required this.diseaseId,
    required this.commonName,
    required this.odiaName,
    required this.hindiName,
    required this.pathogenType,
    required this.affectedCrops,
    required this.causes,
    required this.symptoms,
    required this.mild,
    required this.moderate,
    required this.severe,
    required this.organicAlternative,
    required this.preventionTips,
  });
}