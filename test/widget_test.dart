import 'package:flutter_test/flutter_test.dart';
import 'package:nova_shop/main.dart';

void main() {
  testWidgets('App renders product screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.pumpAndSettle();
    expect(find.text('Nova Oversized Hoodie'), findsOneWidget);
  });
}
