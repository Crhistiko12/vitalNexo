import '../model/business_category.dart';

/// Categorías base de VitalNexo. Los ids son estables para que las
/// sugerencias de servicios y el icono puedan resolverse entre sesiones.
const List<BusinessCategory> kDefaultCategories = [
  BusinessCategory(
    id: 'consultorio',
    name: 'Consultorio',
    iconName: 'consultorio',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'farmacia',
    name: 'Farmacia',
    iconName: 'farmacia',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'optica',
    name: 'Óptica',
    iconName: 'optica',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'pediatria',
    name: 'Pediatría',
    iconName: 'pediatria',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'odontologia',
    name: 'Odontología',
    iconName: 'odontologia',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'laboratorio',
    name: 'Laboratorio',
    iconName: 'laboratorio',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'psicologia',
    name: 'Psicología',
    iconName: 'psicologia',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'nutricion',
    name: 'Nutrición',
    iconName: 'nutricion',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'fisioterapia',
    name: 'Fisioterapia',
    iconName: 'fisioterapia',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'dermatologia',
    name: 'Dermatología',
    iconName: 'dermatologia',
    isCustom: false,
  ),
  BusinessCategory(
    id: 'ginecologia',
    name: 'Ginecología',
    iconName: 'ginecologia',
    isCustom: false,
  ),
  BusinessCategory(id: 'otro', name: 'Otro', iconName: 'otro', isCustom: false),
];
