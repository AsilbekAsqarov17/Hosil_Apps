/// Standardized measurement units per DEC-009.
enum MeasurementUnit {
  kg('KG', 'kg', 'Kilogram'),
  ton('TON', 't', 'Tonna'),
  piece('PIECE', 'dona', 'Dona'),
  liter('LITER', 'l', 'Litr'),
  bag50kg('BAG_50KG', 'qop', 'Qop (50 kg)');

  final String code;
  final String symbol;
  final String labelUz;

  const MeasurementUnit(this.code, this.symbol, this.labelUz);
}
