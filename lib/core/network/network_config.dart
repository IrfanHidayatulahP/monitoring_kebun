import 'package:flutter_dotenv/flutter_dotenv.dart';

class NetworkConfig {
  // Mengambil nilai dari berkas .env menggunakan dotenv.get()
  // defaultValue disiapkan sebagai cadangan jika variabel di .env lupa ditulis
  
  static String get baseUrl => dotenv.get('BASE_URL');
  
  static String get socketUrl => dotenv.get('SOCKET_URL');
  
  static String get deviceSecretKey => dotenv.get('DEVICE_SECRET_KEY', fallback: '');
}