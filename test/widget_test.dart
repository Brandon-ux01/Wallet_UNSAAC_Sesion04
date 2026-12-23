import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac_sesion04/app.dart';
import 'package:wallet_unsaac_sesion04/data/auth_repository.dart';

void main() {
  testWidgets('Wallet muestra login cuando no hay sesión', (tester) async {
    await tester.pumpWidget(WalletApp(repository: InMemoryAuthRepository()));
    await tester.pumpAndSettle();
    expect(find.text('Wallet UNSAAC'), findsOneWidget);
    expect(find.text('Inicia sesión'), findsOneWidget);
  });
}
