import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msal_auth/msal_auth.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const scopes = ['User.Read'];
  const authority = 'https://login.microsoftonline.com/common';

  group('acquireTokenSilent', () {
    final client = PublicClientApplication();
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      messenger.setMockMethodCallHandler(kMethodChannel, (call) async {
        calls.add(call);
        return {
          'accessToken': 'test-token',
          'authenticationScheme': 'Bearer',
          'expiresOn': 1800000000000,
          'authority': authority,
          'scopes': scopes,
          'account': {'id': 'test-account'},
        };
      });
    });

    tearDown(() => messenger.setMockMethodCallHandler(kMethodChannel, null));

    test('uses the access token cache by default', () async {
      await client.acquireTokenSilent(scopes: scopes);

      expect(calls.single.method, 'acquireTokenSilent');
      expect(calls.single.arguments, {
        'scopes': scopes,
        'identifier': null,
        'authority': null,
        'forceRefresh': false,
      });
    });

    test('forwards forceRefresh only for the requested call', () async {
      await client.acquireTokenSilent(
        scopes: scopes,
        identifier: 'test-account',
        authority: authority,
        forceRefresh: true,
      );
      await client.acquireTokenSilent(scopes: scopes);

      expect(calls, hasLength(2));
      expect(calls.first.method, 'acquireTokenSilent');
      expect(calls.first.arguments, {
        'scopes': scopes,
        'identifier': 'test-account',
        'authority': authority,
        'forceRefresh': true,
      });
      expect(calls.last.arguments, containsPair('forceRefresh', false));
    });
  });
}
