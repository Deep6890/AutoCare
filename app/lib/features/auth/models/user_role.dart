/// User roles within an AutoCare service centre organization.
enum UserRole {
  founder('Founder'),
  administrator('Administrator'),
  mechanic('Mechanic');

  const UserRole(this.label);

  /// Human-readable and persisted role label.
  final String label;

  /// Employee-assignable roles (excludes [founder]).
  static const List<UserRole> employeeRoles = <UserRole>[
    UserRole.administrator,
    UserRole.mechanic,
  ];

  /// Parses a persisted string into [UserRole].
  static UserRole fromLabel(String value) {
    for (final UserRole role in UserRole.values) {
      if (role.label == value) {
        return role;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown UserRole');
  }
}
