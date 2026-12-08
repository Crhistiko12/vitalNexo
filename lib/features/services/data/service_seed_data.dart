/// Servicios sugeridos al crear el primer negocio, según su categoría base.
/// Los negocios con categorías personalizadas empiezan sin servicios.
const Map<String, List<String>> kSuggestedServicesByCategoryId = {
  'consultorio': [
    'Consulta general',
    'Consulta especializada',
    'Receta médica',
  ],
  'farmacia': [
    'Venta de medicamentos',
    'Asesoría farmacéutica',
    'Entrega a domicilio',
  ],
  'optica': ['Examen visual', 'Ajuste de lentes', 'Venta de lentes'],
  'pediatria': ['Consulta pediátrica', 'Control de niño sano', 'Vacunación'],
};
