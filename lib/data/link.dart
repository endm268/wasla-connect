import '../l10n/language.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:basic_utils/basic_utils.dart'
    show CryptoUtils, X509Utils, RSAPrivateKey, RSAPublicKey;
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'discovery.dart';
import 'wire.dart';

const phone = MethodChannel('app.wasla/phone');
const _vault = FlutterSecureStorage();
String _secret() {
  final rng = Random.secure();
  return base64UrlEncode(List.generate(32, (_) => rng.nextInt(256)));
}

Map<String, String> _identity() {
  final keys = CryptoUtils.generateRSAKeyPair();
  final key = keys.privateKey as RSAPrivateKey;
  final csr = X509Utils.generateRsaCsrPem(
    {'CN': 'Wasla Connect'},
    key,
    keys.publicKey as RSAPublicKey,
  );
  return {
    'cert': X509Utils.generateSelfSignedCertificate(key, csr, 3650),
    'key': CryptoUtils.encodeRSAPrivateKeyToPem(key),
  };
}

class DeviceLink extends ChangeNotifier {
  Wire? peer;
  Wire? _authenticating;
  String? peerName, notice;
  String localName = Platform.localHostname;
  Json? _saved;
  String? _pin, _invitation;
  List<String> _addresses = [];
  int _port = 0;
  DateTime _expires = DateTime.now();
  SecureServerSocket? _server;
  RawDatagramSocket? _advert;
  Timer? _timer;
  bool busy = false, _disposed = false;
  int _epoch = 0;
  final _guests = <Wire>{};
  bool get desktop => Platform.isWindows;
  String? get profile => _saved == null
      ? null
      : sha256.convert(utf8.encode(_saved!['token'] as String)).toString();
  bool get remembered => _saved != null;
  bool get online => peer != null;
  String get rememberedName => _saved?['name'] as String? ?? '';
  String? get qr => _pin == null || _addresses.isEmpty || remembered
      ? null
      : jsonEncode({
          'wasla': 1,
          'ips': _addresses,
          'port': _port,
          'pin': _pin,
          'invite': _invitation,
          'name': localName,
        });

  void update() {
    if (!_disposed) notifyListeners();
  }

  Future<void> start() async {
    try {
      final value = await _vault.read(key: 'paired-device');
      if (value != null) _saved = jsonDecode(value) as Json;
      if (desktop) {
        await _startDesktop();
      } else {
        localName = await phone.invokeMethod<String>('model') ?? 'Android';
        await phone.invokeMethod('allowNetwork');
        await phone.invokeMethod('pairedState', {'paired': remembered});
      }
      _timer = Timer.periodic(const Duration(seconds: 8), (_) {
        if (desktop) {
          if (!remembered && DateTime.now().isAfter(_expires)) renew();
          unawaited(_refreshAddresses());
        } else if (!online && remembered && !busy) {
          unawaited(reconnect());
        }
      });
      if (!desktop && remembered) await reconnect();
    } catch (e) {
      notice = appLanguage.strings.setupError(e.toString());
    }
    update();
  }

  Future<void> _startDesktop() async {
    var stored = await _vault.read(key: 'tls-identity');
    if (stored == null) {
      stored = jsonEncode(await Isolate.run(_identity));
      await _vault.write(key: 'tls-identity', value: stored);
    }
    final identity = jsonDecode(stored) as Json;
    final pem = identity['cert'] as String;
    _pin = sha256
        .convert(
          base64Decode(
            const LineSplitter()
                .convert(pem)
                .where((s) => !s.startsWith('---'))
                .join(),
          ),
        )
        .toString();
    final tls = SecurityContext()
      ..useCertificateChainBytes(utf8.encode(pem))
      ..usePrivateKeyBytes(utf8.encode(identity['key'] as String));
    _server = await SecureServerSocket.bind(
      InternetAddress.anyIPv4,
      47841,
      tls,
    );
    _port = _server!.port;
    _server!.listen(_accept, onError: (Object _) {});
    try {
      _advert = await advertise(_pin!, _port);
    } on SocketException {
      notice = appLanguage.strings.discoveryUnavailable;
    }
    await _refreshAddresses();
    renew();
  }

  Future<void> _refreshAddresses() async {
    try {
      final ips = await localAddresses();
      if (!listEquals(ips, _addresses)) {
        _addresses = ips;
        update();
      }
    } on SocketException {
      /* The network interface is changing. */
    }
  }

  void renew() {
    _invitation = _secret();
    _expires = DateTime.now().add(const Duration(minutes: 3));
    update();
  }

  void _accept(SecureSocket socket) {
    if (_guests.length >= 8 || _disposed) {
      socket.destroy();
      return;
    }
    late final Wire wire;
    var authorized = false;
    Json? enrollment;
    wire = Wire(socket, (op, args) async {
      if (authorized) {
        if (op == 'ready' && _authenticating == wire) {
          if (enrollment != null) {
            await _vault.write(
              key: 'paired-device',
              value: jsonEncode(enrollment),
            );
            _saved = enrollment;
            _invitation = null;
          }
          _authenticating = null;
          _attach(wire, _saved!['name'] as String);
          return {};
        }
        if (op == 'ping') return {};
        if (op == 'forget' && peer == wire) {
          await _erase();
          Timer(const Duration(milliseconds: 200), wire.close);
          return {};
        }
        throw StateError(appLanguage.strings.unavailableRequest);
      }
      final token = args['token'];
      if (op != 'hello' ||
          token is! String ||
          token.length != 44 ||
          peer != null ||
          _authenticating != null ||
          busy) {
        throw StateError(appLanguage.strings.pairFailed);
      }
      busy = true;
      try {
        if (_saved == null) {
          if (DateTime.now().isAfter(_expires) ||
              args['invite'] != _invitation ||
              _invitation == null) {
            throw StateError(appLanguage.strings.expired);
          }
          enrollment = {'token': token, 'name': _shortName(args['name'])};
        } else if (token != _saved!['token']) {
          throw StateError(appLanguage.strings.notPaired);
        }
        wire.profile = sha256.convert(utf8.encode(token)).toString();
        wire.enhanced = args['library'] == 1;
        wire.supportsTransferNotices = args['transferNotices'] == true;
        authorized = true;
        _authenticating = wire;
        return {'name': localName};
      } finally {
        busy = false;
      }
    });
    _guests.add(wire);
    final guard = Timer(const Duration(seconds: 8), () {
      if (peer != wire) wire.close();
    });
    unawaited(
      wire.closed.then((_) {
        guard.cancel();
        if (_authenticating == wire) _authenticating = null;
        _guests.remove(wire);
      }),
    );
    unawaited(wire.listen());
  }

  Future<void> pair(String code) async {
    if (desktop || remembered || busy) return;
    final d = jsonDecode(code);
    if (d is! Json ||
        d['wasla'] != 1 ||
        d['ips'] is! List ||
        (d['ips'] as List).isEmpty ||
        (d['ips'] as List).length > 64 ||
        d['port'] is! int ||
        d['port'] < 1 ||
        d['port'] > 65535 ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(d['pin'].toString()) ||
        d['invite'] is! String ||
        (d['invite'] as String).length != 44) {
      throw FormatException(appLanguage.strings.scanWasla);
    }
    await _connect({...d, 'token': _secret()}, first: true);
  }

  Future<void> reconnect() async {
    if (busy || online || _saved == null) return;
    try {
      await _connect(Map.of(_saved!), first: false);
    } catch (_) {
      /* The retained pairing will retry when the LAN is reachable. */
    }
  }

  Future<void> _connect(Json info, {required bool first}) async {
    busy = true;
    update();
    final epoch = _epoch;
    Wire? candidate;
    try {
      final pin = info['pin'] as String;
      final addresses = <(String, int)>[];
      if (!first) {
        try {
          final found = await discover(pin);
          if (found != null) addresses.add(found);
        } on SocketException {
          /* Try the stored endpoint. */
        }
      }
      for (final ip in (info['ips'] as List).whereType<String>()) {
        if (InternetAddress.tryParse(ip)?.type == InternetAddressType.IPv4) {
          addresses.add((ip, info['port'] as int));
        }
      }
      for (final address in addresses.toSet()) {
        if (_epoch != epoch || _disposed) return;
        SecureSocket? socket;
        try {
          socket = await SecureSocket.connect(
            address.$1,
            address.$2,
            timeout: const Duration(seconds: 3),
            context: SecurityContext(withTrustedRoots: false),
            onBadCertificate: (cert) =>
                sha256.convert(cert.der).toString() == pin,
          );
          final cert = socket.peerCertificate;
          if (cert == null || sha256.convert(cert.der).toString() != pin) {
            socket.destroy();
            continue;
          }
        } on SocketException {
          continue;
        } on HandshakeException {
          continue;
        } on TimeoutException {
          continue;
        }
        final wire = candidate = Wire(socket, (op, args) async {
          if (peer != candidate)
            throw StateError(appLanguage.strings.incompletePair);
          if (op == 'forget') {
            await _erase();
            Timer(const Duration(milliseconds: 200), () => candidate?.close());
            return {};
          }
          if (op == 'ping') return {};
          const remote = {
            'roots',
            'list',
            'openRead',
            'read',
            'closeRead',
            'openWrite',
            'write',
            'commit',
            'cancel',
            'mkdir',
            'transferComplete',
            'digest',
            'finishJob',
            'shareList',
            'shareOpen',
            'shareRead',
            'shareClose',
            'shareAck',
          };
          if (!remote.contains(op))
            throw StateError(appLanguage.strings.unavailableRequest);
          return Map<String, dynamic>.from(
            await phone.invokeMapMethod<String, dynamic>(
                  op,
                  op.startsWith('share')
                      ? {
                          ...args,
                          'peer': sha256
                              .convert(utf8.encode(info['token'] as String))
                              .toString(),
                        }
                      : args,
                ) ??
                {},
          );
        });
        unawaited(wire.listen());
        final reply = await wire.call('hello', {
          'name': localName,
          'token': info['token'],
          'transferNotices': true,
          'library': 1,
          if (info['invite'] != null) 'invite': info['invite'],
        });
        if (epoch != _epoch || _disposed) {
          wire.close();
          return;
        }
        final saved = {
          'name': _shortName(reply['name']),
          'pin': pin,
          'token': info['token'],
          'ips': [address.$1],
          'port': address.$2,
          if (info['invite'] != null) 'invite': info['invite'],
        };
        await _vault.write(key: 'paired-device', value: jsonEncode(saved));
        _saved = saved;
        _attach(wire, saved['name'] as String);
        await wire.call('ready');
        if (epoch == _epoch && !_disposed) {
          await phone.invokeMethod('pairedState', {'paired': true});
        }
        if (saved.remove('invite') != null && _epoch == epoch) {
          await _vault.write(key: 'paired-device', value: jsonEncode(saved));
        }
        return;
      }
      throw StateError(appLanguage.strings.unreachable);
    } catch (e) {
      candidate?.close();
      notice = e.toString();
      rethrow;
    } finally {
      busy = false;
      update();
    }
  }

  void _attach(Wire wire, String name) {
    peer = wire;
    peerName = name;
    notice = null;
    update();
    final heartbeat = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (wire.working) return;
      try {
        await wire.call('ping');
      } catch (_) {
        wire.close();
      }
    });
    unawaited(
      wire.closed.then((_) async {
        heartbeat.cancel();
        if (peer != wire) return;
        peer = null;
        peerName = null;
        if (!desktop) await phone.invokeMethod('endSession');
        update();
      }),
    );
  }

  Future<void> _erase() async {
    _epoch++;
    _authenticating?.close();
    _authenticating = null;
    await _vault.delete(key: 'paired-device');
    _saved = null;
    if (!desktop) await phone.invokeMethod('pairedState', {'paired': false});
    if (desktop) renew();
    update();
  }

  Future<void> forget() async {
    final wire = peer;
    if (wire != null) {
      try {
        await wire.call('forget').timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    await _erase();
    wire?.close();
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _timer?.cancel();
    _advert?.close();
    _server?.close();
    peer?.close();
    for (final w in _guests.toList()) {
      w.close();
    }
    super.dispose();
  }
}

String _shortName(dynamic value) {
  final name = value.toString().trim();
  return name.substring(0, min(80, name.length));
}
