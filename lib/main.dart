import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthRepository repository;
  try {
    await Firebase.initializeApp();
    repository = FirebaseAuthRepository();
  } catch (_) {
    repository = InMemoryAuthRepository();
  }
  runApp(WalletApp(repository: repository));
}
