import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/data/page_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('missale/page_keys');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final sent = <bool>[];

  setUp(() {
    sent.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'setEnabled') sent.add(call.arguments as bool);
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> press(int direction) => messenger.handlePlatformMessage(
    channel.name,
    const StandardMethodCodec().encodeMethodCall(MethodCall('turn', direction)),
    (_) {},
  );

  test(
    'a score opened over the Mass gives the keys back when it closes',
    () async {
      final mass = <int>[], score = <int>[];
      final massClaim = PageKeys.claim(mass.add, enabled: true);
      expect(sent.last, isTrue);

      // The Mass opens a chant: keys released, the score's reader claims them.
      massClaim.enabled = false;
      final scoreClaim = PageKeys.claim(score.add, enabled: true);
      await press(1);
      expect(score, [1]);
      expect(mass, isEmpty);

      // Back: the Mass re-enables before the score's reader is disposed.
      massClaim.enabled = true;
      scoreClaim.release();
      expect(sent.last, isTrue);
      await press(-1);
      expect(mass, [-1]);
      expect(score, [1]);

      massClaim.release();
      expect(sent.last, isFalse);
    },
  );
}
