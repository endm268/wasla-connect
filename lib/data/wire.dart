import '../l10n/language.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;
import 'dart:typed_data';

typedef Json = Map<String, dynamic>;
typedef RequestHandler = Future<Json> Function(String operation, Json args);

/// TLS carries length-prefixed messages. A slow peer cannot allocate an
/// unbounded message, and a closed connection rejects all outstanding requests.
class Wire {
  Wire(this.socket, this.handle) {
    socket.setOption(SocketOption.tcpNoDelay, true);
  }
  bool enhanced = false;
  String profile = '';
  bool supportsTransferNotices = false;
  final SecureSocket socket;
  final RequestHandler handle;
  final _pending = <int, Completer<Json>>{};
  final _closed = Completer<void>();
  int _next = 0;
  bool _handling = false;
  bool get working => _handling || _pending.isNotEmpty;
  Future<void> get closed => _closed.future;

  Future<void> listen() async {
    try {
      await for (final frame in _frames(socket)) {
        final msg = jsonDecode(utf8.decode(frame)) as Json;
        final id = msg['id'] as int;
        if (msg.containsKey('op')) {
          Json reply;
          _handling = true;
          try {
            reply = {
              'id': id,
              'result': await handle(msg['op'] as String, msg['args'] as Json),
            };
          } catch (error) {
            reply = {'id': id, 'error': error.toString()};
          } finally {
            _handling = false;
          }
          _send(reply);
        } else {
          final response = _pending.remove(id);
          if (response == null) continue;
          if (msg.containsKey('error')) {
            response.completeError(StateError(msg['error'].toString()));
          } else {
            response.complete(msg['result'] as Json);
          }
        }
      }
    } catch (_) {
      // Shutdown below also wakes callers after transport or decoding failures.
    } finally {
      close();
    }
  }

  Future<Json> call(String op, [Json args = const {}]) async {
    if (_closed.isCompleted)
      throw StateError(appLanguage.strings.connectionLost);
    final id = ++_next;
    final answer = _pending[id] = Completer<Json>();
    try {
      _send({'id': id, 'op': op, 'args': args});
      return await answer.future.timeout(
        op == 'digest' || op == 'openWrite' || op == 'ping'
            ? const Duration(minutes: 5)
            : const Duration(seconds: 30),
      );
    } finally {
      _pending.remove(id);
    }
  }

  void _send(Json message) {
    final bytes = utf8.encode(jsonEncode(message));
    if (bytes.length > _maxSize)
      throw FormatException(appLanguage.strings.largeMessage);
    final header = ByteData(4)..setUint32(0, bytes.length);
    socket.add(header.buffer.asUint8List());
    socket.add(bytes);
  }

  void close() {
    if (_closed.isCompleted) return;
    _closed.complete();
    for (final item in _pending.values) {
      if (!item.isCompleted)
        item.completeError(StateError(appLanguage.strings.connectionLost));
    }
    _pending.clear();
    socket.destroy();
  }
}

const _maxSize = 4 * 1024 * 1024;

Stream<Uint8List> _frames(Stream<Uint8List> input) async* {
  final header = Uint8List(4);
  Uint8List? body;
  var used = 0;
  await for (final chunk in input) {
    var offset = 0;
    while (offset < chunk.length) {
      final target = body ?? header;
      final count = min(target.length - used, chunk.length - offset);
      target.setRange(used, used + count, chunk, offset);
      used += count;
      offset += count;
      if (used != target.length) continue;
      used = 0;
      if (body == null) {
        final size = ByteData.sublistView(header).getUint32(0);
        if (size == 0 || size > _maxSize)
          throw const FormatException('message size');
        body = Uint8List(size);
      } else {
        yield body;
        body = null;
      }
    }
  }
}
