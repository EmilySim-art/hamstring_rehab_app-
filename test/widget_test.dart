import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hamstring_rehab_app/data/record_repository.dart';
import 'package:hamstring_rehab_app/providers/record_provider.dart';
import 'package:hamstring_rehab_app/screens/home/home_screen.dart';

void main() {
  testWidgets('홈 화면이 오늘의 운동 시작 버튼을 보여준다', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => RecordProvider(RecordRepository()),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('오늘의 운동 시작하기'), findsOneWidget);
  });
}
