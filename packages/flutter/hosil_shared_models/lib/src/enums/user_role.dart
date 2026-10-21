/// Supported platform user roles in the Hosil ecosystem.
enum UserRole {
  farmer('FARMER', 'Fermer'),
  buyer('BUYER', 'Xaridor'),
  supplier('SUPPLIER', 'Taʼminotchi'),
  carrier('CARRIER', 'Tashuvchi'),
  adminOperator('ADMIN_OPERATOR', 'Operator'),
  adminSupervisor('ADMIN_SUPERVISOR', 'Boshqaruvchi'),
  supportOperator('SUPPORT_OPERATOR', 'Qoʻllab-quvvatlash');

  final String code;
  final String labelUz;

  const UserRole(this.code, this.labelUz);

  static UserRole fromCode(String code) {
    return UserRole.values.firstWhere(
      (r) => r.code == code,
      orElse: () => UserRole.farmer,
    );
  }
}
