import 'package:dental_trait_recorder/ui/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';

void main() {
  testWidgets('Forgot password? says what to do, without sending a link the app cannot follow', (tester) async {
    SharedPreferences.setMockInitialValues({'tips_on': false});
    final auth = FakeAuth();
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: SignInScreen(auth: auth))));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('whoever runs your team\'s server'), findsOneWidget);
    expect(find.textContaining('Your projects and role stay'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });
}
