import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Basic widget test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            title: const Text('浮生杂笺 FloNote'),
          ),
          body: const Center(
            child: Text('测试应用'),
          ),
        ),
      ),
    );
    
    expect(find.text('浮生杂笺 FloNote'), findsOneWidget);
    expect(find.text('测试应用'), findsOneWidget);
  });
}