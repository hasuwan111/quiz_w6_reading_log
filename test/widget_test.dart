import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_w6_reading_log/config.dart';
import 'package:quiz_w6_reading_log/main.dart';
import 'package:quiz_w6_reading_log/validators.dart';

Future<void> _openAddScreen(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
}

Future<void> _addBook(WidgetTester tester, String title, String pages) async {
  await _openAddScreen(tester);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'ชื่อหนังสือ'),
    title,
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'จำนวนหน้า'),
    pages,
  );
  await tester.tap(find.text('บันทึก'));
  await tester.pumpAndSettle();
}

void main() {
  group('config & validators unit tests', () {
    test('config computes limits from studentId 67108951', () {
      expect(studentId, '67108951');
      expect(minTitle, 4);
      expect(maxPages, 300);
    });

    test('validateTitle checks required, minTitle boundary, and trim', () {
      expect(validateTitle(null), isNotNull);
      expect(validateTitle(''), isNotNull);
      expect(validateTitle('   '), isNotNull);
      expect(validateTitle('abc'), 'ชื่อหนังสือต้องยาวอย่างน้อย 4 ตัวอักษร');
      expect(validateTitle('  Dart  '), isNull);
    });

    test('validatePages checks required, integer, and 1..maxPages bounds', () {
      expect(validatePages(null), isNotNull);
      expect(validatePages(''), isNotNull);
      expect(validatePages('12.5'), isNotNull);
      expect(validatePages('abc'), isNotNull);
      expect(validatePages('0'), 'จำนวนหน้าต้องอยู่ระหว่าง 1–300 หน้า');
      expect(validatePages('301'), 'จำนวนหน้าต้องอยู่ระหว่าง 1–300 หน้า');
      expect(validatePages('1'), isNull);
      expect(validatePages('300'), isNull);
    });
  });

  group('ReadingLogApp widget tests (P1-P5)', () {
    testWidgets('P1: AppBar shows studentId, empty state, and 0/0 counter', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ReadingLogApp());

      expect(find.textContaining('67108951'), findsOneWidget);
      expect(find.text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'), findsOneWidget);
      expect(find.text('อ่านจบ 0/0 เล่ม'), findsOneWidget);
    });

    testWidgets(
      'P2: AddScreen validates empty/invalid inputs and trims valid input',
      (WidgetTester tester) async {
        await tester.pumpWidget(const ReadingLogApp());
        await _openAddScreen(tester);

        // Submit empty form
        await tester.tap(find.text('บันทึก'));
        await tester.pump();
        expect(find.text('กรุณากรอกชื่อหนังสือ'), findsOneWidget);
        expect(find.text('กรุณากรอกจำนวนหน้า'), findsOneWidget);
        expect(find.text('เพิ่มหนังสือ'), findsOneWidget);

        // Submit boundary-invalid inputs
        await tester.enterText(
          find.widgetWithText(TextFormField, 'ชื่อหนังสือ'),
          'abc',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'จำนวนหน้า'),
          '301',
        );
        await tester.tap(find.text('บันทึก'));
        await tester.pump();
        expect(
          find.text('ชื่อหนังสือต้องยาวอย่างน้อย 4 ตัวอักษร'),
          findsOneWidget,
        );
        expect(
          find.text('จำนวนหน้าต้องอยู่ระหว่าง 1–300 หน้า'),
          findsOneWidget,
        );
        expect(find.text('เพิ่มหนังสือ'), findsOneWidget);

        // Submit valid trimmed input
        await tester.enterText(
          find.widgetWithText(TextFormField, 'ชื่อหนังสือ'),
          '  Dart  ',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'จำนวนหน้า'),
          '120',
        );
        await tester.tap(find.text('บันทึก'));
        await tester.pumpAndSettle();

        expect(find.text('Dart'), findsOneWidget);
        expect(find.text('120'), findsOneWidget);
        expect(find.text('อ่านจบ 0/1 เล่ม'), findsOneWidget);
      },
    );

    testWidgets('P4: Back on AddScreen returns null and keeps list unchanged', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ReadingLogApp());
      await _openAddScreen(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่อหนังสือ'),
        'Unsaved Book',
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Unsaved Book'), findsNothing);
      expect(find.text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'), findsOneWidget);
      expect(find.text('อ่านจบ 0/0 เล่ม'), findsOneWidget);
    });

    testWidgets(
      'P3 & P5: Row+CircleAvatar layout (no ListTile), 90+ char title has no overflow, and Detail marks finished',
      (WidgetTester tester) async {
        await tester.pumpWidget(const ReadingLogApp());

        const longTitle =
            'Flutter State Management and Multi-Screen Navigation Patterns for Mobile Application Development Edition';
        expect(longTitle.length, greaterThanOrEqualTo(90));

        await _addBook(tester, '  Dart  ', '120');
        await _addBook(tester, 'Clean Code', '250');
        await _addBook(tester, longTitle, '300');

        expect(tester.takeException(), isNull);
        expect(find.byType(ListTile), findsNothing);
        expect(find.byType(CircleAvatar), findsNWidgets(3));
        expect(find.byType(Row), findsAtLeastNWidgets(3));
        expect(find.text('อ่านจบ 0/3 เล่ม'), findsOneWidget);
        expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(3));

        // P5: open first book and mark finished
        await tester.tap(find.text('Dart'));
        await tester.pumpAndSettle();

        expect(find.text('รายละเอียด'), findsOneWidget);
        expect(find.text('Dart'), findsOneWidget);
        expect(find.text('จำนวนหน้า: 120 หน้า'), findsOneWidget);
        expect(find.text('อ่านจบแล้ว'), findsOneWidget);

        await tester.tap(find.text('อ่านจบแล้ว'));
        await tester.pumpAndSettle();

        final dartText = tester.widget<Text>(find.text('Dart'));
        expect(dartText.style?.decoration, TextDecoration.lineThrough);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
        expect(find.text('อ่านจบ 1/3 เล่ม'), findsOneWidget);
      },
    );
  });
}
