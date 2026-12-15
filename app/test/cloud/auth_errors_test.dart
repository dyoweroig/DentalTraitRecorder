import 'dart:io';

import 'package:dental_trait_recorder/cloud/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Response;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('a connection cut while signing in is told in plain words', () async {
    final auth = SupabaseAuthService(SupabaseClient('https://abc.supabase.co', 'key',
        httpClient: MockClient((_) async => throw const HandshakeException('Connection terminated during handshake')),
        authOptions: const AuthClientOptions(autoRefreshToken: false)));
    await expectLater(
        auth.signIn('a@uni.edu', 'x'),
        throwsA(isA<AuthFailure>().having(
            (e) => e.message, 'message', "Couldn't reach the server. Check your internet connection.")));
  });

  for (final (answer, told) in [
    (
      '{"code":400,"error_code":"email_address_not_authorized","msg":"Email address \\"a@uni.edu\\" cannot be used as it is not authorized"}',
      'This server cannot send you the confirmation email. Ask whoever runs it to create your account.'
    ),
    (
      '{"code":422,"error_code":"signup_disabled","msg":"Signups not allowed for this instance"}',
      'This server does not accept new accounts. Ask whoever runs it to create yours.'
    ),
  ]) {
    test('Create account refused: $told', () async {
      final auth = SupabaseAuthService(SupabaseClient('https://abc.supabase.co', 'key',
          httpClient: MockClient((_) async => Response(answer, 422, headers: {'content-type': 'application/json'})),
          authOptions: const AuthClientOptions(autoRefreshToken: false, authFlowType: AuthFlowType.implicit)));
      await expectLater(auth.signUp('a@uni.edu', 'password1'),
          throwsA(isA<AuthFailure>().having((e) => e.message, 'message', told)));
    });
  }
}
