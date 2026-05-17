import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:weatherapp/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows weather app start screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherApp());
    await tester.pumpAndSettle();

    expect(find.text('Weather App'), findsOneWidget);
    expect(find.text('Bắt đầu bằng một thành phố'), findsOneWidget);
  });
}
