import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:async';

class SocketService {
  final String socketUrl;
  IO.Socket? _socket;

  final _sensorDataController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _settingUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get sensorDataStream =>
      _sensorDataController.stream;
  Stream<Map<String, dynamic>> get settingUpdateStream =>
      _settingUpdateController.stream;

  SocketService({required this.socketUrl});

  void connect(String token) {
    _socket?.disconnect();

    _socket = IO.io(
      socketUrl,
      IO.OptionBuilder().setTransports(['websocket']).disableAutoConnect()
      // Kirim query token sesuai permintaan eksklusif di app.js backend
      .setQuery({'token': token}).build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('[FLUTTER SOCKET] Sukses Terhubung! Pengguna Terautentikasi.');
    });

    // Menangkap pesan welcome dari io.on('connection') di app.js
    _socket!.on('welcome', (data) {
      print('[FLUTTER SOCKET] Pesan Server: ${data['message']}');
    });

    _socket!.on('sensor_data_update', (data) {
      _sensorDataController.add(Map<String, dynamic>.from(data));
    });

    _socket!.on('setting_update', (data) {
      _settingUpdateController.add(Map<String, dynamic>.from(data));
    });

    _socket!.onConnectError((err) {
      print('[FLUTTER SOCKET] Koneksi Error: $err');
    });

    _socket!.onDisconnect((_) {
      print('[FLUTTER SOCKET] Koneksi Terputus.');
    });
  }

  void disconnect() {
    _socket?.disconnect();
  }
}
