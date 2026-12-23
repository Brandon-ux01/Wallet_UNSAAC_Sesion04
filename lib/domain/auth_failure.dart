enum AuthFailureReason {
  invalidEmail,
  weakPassword,
  emailAlreadyInUse,
  userNotFound,
  wrongPassword,
  operationNotAllowed,
  network,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.reason, this.message);

  final AuthFailureReason reason;
  final String message;

  @override
  String toString() => message;
}

class AuthMessages {
  static String forCode(String code, {required bool registering}) {
    switch (code) {
      case 'invalid-email':
        return 'Ingresa un correo válido.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'operation-not-allowed':
        return 'El acceso con correo y contraseña no está habilitado.';
      case 'network-request-failed':
        return 'No se pudo conectar. Revisa tu conexión a internet.';
      default:
        return registering
            ? 'No se pudo crear la cuenta.'
            : 'No se pudo iniciar sesión.';
    }
  }
}
