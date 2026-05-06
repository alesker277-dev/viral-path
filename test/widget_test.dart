import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// BURAYA DİQQƏT: pubspec.yaml-da 'name: vital_path' olduğu üçün import belə olmalıdır:
import 'package:vital_path/main.dart'; 

void main() {
  testWidgets('VitalPath tətbiq testi', (WidgetTester tester) async {
    // 'isLoggedIn' parametrini göndərməyi unutmuruq
    await tester.pumpWidget(const VitalPathApp(isLoggedIn: true)); 

    await tester.pump();

    // Tətbiqin daxilində MaterialApp olub-olmadığını yoxlayırıq
    expect(find.byType(MaterialApp), findsOneWidget);
    
    debugPrint("VitalPath: Test uğurla tamamlandı!");
  });
}