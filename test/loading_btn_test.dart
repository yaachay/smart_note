import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_note/core/presentation/buttons/loading_btn.dart';

void main() {
  testWidgets('shows button content and responds while idle', (tester) async {
    var wasPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoadingBtn(text: 'Save', onPressed: () => wasPressed = true),
        ),
      ),
    );

    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.byType(CupertinoButton));
    expect(wasPressed, isTrue);
  });

  testWidgets('shows a loading indicator and disables interaction', (
    tester,
  ) async {
    var wasPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoadingBtn(text: 'Save', onPressed: () => wasPressed = true),
        ),
      ),
    );

    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.byType(CupertinoButton));
    expect(wasPressed, isFalse);
  });
}
