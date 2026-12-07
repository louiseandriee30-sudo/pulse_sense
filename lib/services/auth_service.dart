class LocalAuthService {
  Future<String?> signIn({
    required String username,
    required String password,
  }) async {
    if (username.trim() == 'nurse' && password == 'pulse123') {
      return 'Nurse Maria Santos';
    }
    return null;
  }
}
