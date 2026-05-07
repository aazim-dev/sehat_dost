import 'package:flutter_test/flutter_test.dart';
import 'package:sehat_dost/main.dart';

void main() {
  testWidgets('Sehat Dost smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SehatDostApp());
  });
}