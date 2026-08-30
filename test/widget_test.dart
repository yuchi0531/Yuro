import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asmrapp/common/constants/strings.dart';

void main() {
  test('App constants are sane', () {
    expect(Strings.appName, 'asmr.one');
    expect(Strings.retry, isNotEmpty);
    expect(Strings.loading, isNotEmpty);
  });

  testWidgets('MaterialApp can be built', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: const Scaffold(body: Text('test'))),
    );
    expect(find.text('test'), findsOneWidget);
  });
}
