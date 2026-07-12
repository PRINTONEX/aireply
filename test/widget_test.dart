import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aireply/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AIReplyApp());
    expect(find.text('AI Reply'), findsOneWidget);
  });
}
