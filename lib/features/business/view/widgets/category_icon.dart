import 'package:material_ui/material_ui.dart';

IconData iconForCategory(String? iconName) {
  switch (iconName) {
    case 'consultorio':
      return Icons.medical_services_outlined;
    case 'farmacia':
      return Icons.local_pharmacy_outlined;
    case 'optica':
      return Icons.visibility_outlined;
    case 'pediatria':
      return Icons.child_care_outlined;
    case 'odontologia':
      return Icons.medical_information_outlined;
    case 'laboratorio':
      return Icons.science_outlined;
    case 'psicologia':
      return Icons.psychology_outlined;
    case 'nutricion':
      return Icons.restaurant_outlined;
    case 'fisioterapia':
      return Icons.accessibility_new_outlined;
    case 'dermatologia':
      return Icons.spa_outlined;
    case 'ginecologia':
      return Icons.female_outlined;
    case 'otro':
    default:
      return Icons.local_hospital_outlined;
  }
}
