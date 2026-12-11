class RoleUtils {
  RoleUtils._();

  /// Normalizes backend role strings such as "ADMIN", "ROLE_ADMIN", "user",
  /// "ROLE_USER". Unknown or missing roles return "" and never receive admin
  /// privileges.
  static String normalize(String? rawRole) {
    if (rawRole == null) return '';
    var cleaned = rawRole.trim().toUpperCase();
    if (cleaned.startsWith('ROLE_')) {
      cleaned = cleaned.substring(5);
    }
    if (cleaned == 'ADMIN') return 'ADMIN';
    if (cleaned == 'USER') return 'USER';
    return '';
  }

  static bool isAdmin(String? rawRole) => normalize(rawRole) == 'ADMIN';

  static bool isUser(String? rawRole) => normalize(rawRole) == 'USER';
}

