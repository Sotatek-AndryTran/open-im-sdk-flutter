import 'package:flutter/services.dart';
import 'package:flutter_openim_sdk/flutter_openim_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the fork's patch that makes `offlinePushInfo` optional.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_openim_sdk');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final manager = MessageManager(channel);
  final calls = <MethodCall>[];

  // The app always sends messages that native created, so build them from JSON.
  Message message() => Message.fromJson({'clientMsgID': 'msg-1'});

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return '{"clientMsgID":"msg-1"}';
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final senders = <String, Future<Message> Function(OfflinePushInfo?)>{
    'sendMessage': (info) => manager.sendMessage(
      message: message(),
      userID: 'peer',
      offlinePushInfo: info,
    ),
    'sendMessageNotOss': (info) => manager.sendMessageNotOss(
      message: message(),
      userID: 'peer',
      offlinePushInfo: info,
    ),
  };

  senders.forEach((method, send) {
    test(
      '$method leaves a null offlinePushInfo out of the native call',
      () async {
        final sent = await send(null);

        expect(sent.clientMsgID, 'msg-1');
        expect(calls.single.method, method);
        final arguments = calls.single.arguments as Map;
        expect(arguments['ManagerName'], 'messageManager');
        expect(arguments['userID'], 'peer');
        expect(arguments.containsKey('offlinePushInfo'), isFalse);
      },
    );

    test('$method forwards offlinePushInfo when provided', () async {
      await send(OfflinePushInfo(title: 'Message', desc: 'hello'));

      final info = (calls.single.arguments as Map)['offlinePushInfo'] as Map;
      expect(info['title'], 'Message');
      expect(info['desc'], 'hello');
    });
  });

  test('offlinePushInfo can be omitted', () async {
    await manager.sendMessage(message: message(), userID: 'peer');
    await manager.sendMessageNotOss(message: message(), userID: 'peer');

    for (final call in calls) {
      expect((call.arguments as Map).containsKey('offlinePushInfo'), isFalse);
    }
    expect(calls, hasLength(2));
  });
}
