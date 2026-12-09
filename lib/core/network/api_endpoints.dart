class ApiEndpoints {
  ApiEndpoints._();

  static const login = 'login';
  static const currentUser = 'me';
  static const logout = 'logout';
  static const departments = 'departments';
  static const users = 'users';
  static const roles = 'roles';
  static const healthCheck = '/up';

  static String user(int id) => '$users/$id';
  static String userStatus(int id) => '${user(id)}/status';
}
