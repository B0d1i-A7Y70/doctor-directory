import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:doctor_directory/main.dart';
import 'package:doctor_directory/services/directory_repository.dart';
import 'package:doctor_directory/services/auth_service.dart';

void main() {
  testWidgets('Doctor Directory smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DirectoryRepository()),
          ChangeNotifierProvider(create: (_) => AuthService()),
        ],
        child: const DoctorDirectoryApp(),
      ),
    );

    // Verify splash screen elements render
    expect(find.text('دليل الأطباء'), findsWidgets);
    expect(find.text('ابدأ التصفح الآن'), findsOneWidget);
  });
}
