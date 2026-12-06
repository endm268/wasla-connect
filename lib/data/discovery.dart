import 'dart:async';
import 'dart:convert';
import 'dart:io';

const discoveryPort = 47842;

Future<List<String>> localAddresses() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  return interfaces
      .expand((i) => i.addresses)
      .map((ip) => ip.address)
      .toSet()
      .toList();
}

Future<RawDatagramSocket> advertise(String pin, int port) async {
  final sock = await RawDatagramSocket.bind(
    InternetAddress.anyIPv4,
    discoveryPort,
  );
  final query = 'wasla/1 find $pin';
  final reply = utf8.encode('wasla/1 here $pin $port');
  sock.listen((event) {
    if (event != RawSocketEvent.read) return;
    final data = sock.receive();
    if (data != null &&
        data.data.length == query.length &&
        utf8.decode(data.data, allowMalformed: true) == query) {
      sock.send(reply, data.address, data.port);
    }
  });
  return sock;
}

Future<(String, int)?> discover(String pin) async {
  final sock = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
  try {
    sock.broadcastEnabled = true;
    final result = Completer<(String, int)?>();
    sock.listen((event) {
      if (event != RawSocketEvent.read || result.isCompleted) return;
      final data = sock.receive();
      if (data == null || data.data.length > 180) return;
      final fields = utf8.decode(data.data, allowMalformed: true).split(' ');
      if (fields.length != 4 || fields.take(3).join(' ') != 'wasla/1 here $pin')
        return;
      final port = int.tryParse(fields.last);
      if (port != null && port > 0 && port <= 65535)
        result.complete((data.address.address, port));
    });
    sock.send(
      utf8.encode('wasla/1 find $pin'),
      InternetAddress('255.255.255.255'),
      discoveryPort,
    );
    return await result.future.timeout(
      const Duration(milliseconds: 1100),
      onTimeout: () => null,
    );
  } finally {
    sock.close();
  }
}
