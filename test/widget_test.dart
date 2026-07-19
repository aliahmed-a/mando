import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mando/app.dart';

void main() {
  // flutter_secure_storage talks to native platform code over this channel;
  // stub it out so tests don't depend on a real secure storage backend.
  const secureStorageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      secureStorageChannel,
      (call) async => call.method == 'read' ? null : null,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      secureStorageChannel,
      null,
    );
  });

  testWidgets('shows the login screen when signed out', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MandoApp()));
    // Avoid pumpAndSettle: the splash screen's CircularProgressIndicator
    // animates indefinitely and would make it time out.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Sign in to continue'), findsOneWidget);
  });
}
