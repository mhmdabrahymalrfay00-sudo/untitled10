import 'package:flutter_test/flutter_test.dart';
import 'package:untitled10/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const YallaShootAdminApp());
  });
}
