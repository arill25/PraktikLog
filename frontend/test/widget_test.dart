import 'package:flutter_test/flutter_test.dart';
import 'package:praktiklog/app/app.dart';

void main() {
  testWidgets('Menampilkan halaman Login PraktikLog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PraktikLogApp());

    expect(find.text('PraktikLog'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
