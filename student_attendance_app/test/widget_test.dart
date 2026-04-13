// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_app/main.dart'; // Replace 'jkuat_attendance_app' with your actual project name from pubspec.yaml

void main() {
  testWidgets('Login Screen UI Test', (WidgetTester tester) async {
    // 1. Load the App
    // Note: We are testing the UI widgets, not the Firebase connection.
    await tester.pumpWidget(const AttendanceApp());

    // 2. Check if the Student ID field is visible
    expect(find.byType(TextField), findsNWidgets(2)); // ID and Password fields
    
    // 3. Check for the Login Button text
    expect(find.text('Verify & Sign In'), findsOneWidget);

    // 4. Check for the JKUAT Title
    expect(find.text('JKUAT Mobile Attendance'), findsOneWidget);
  });
}