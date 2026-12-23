import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
  });

  final String uid;
  final String email;
  final String? displayName;

  String get label =>
      (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : email;

  String get initial {
    final text = label.trim();
    return text.isEmpty ? '?' : text[0].toUpperCase();
  }

  @override
  List<Object?> get props => [uid, email, displayName];
}
