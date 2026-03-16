import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const TransitSleepAlarmApp());
    expect(find.text('Transit Sleep Alarm'), findsOneWidget);
  });
}
