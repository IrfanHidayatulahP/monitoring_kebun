import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mobile_anggur/presentation/screens/login_screen.dart';

// Import Network & Config
import 'core/network/api_client.dart';
import 'core/network/socket_service.dart';
import 'core/network/network_config.dart';

// Import Repositories
import 'data/repositories/auth_repository.dart';
import 'data/repositories/sensor_repository.dart';

// Import Blocs
import 'logic/auth_bloc/auth_bloc.dart';
import 'logic/sensor_bloc/sensor_bloc.dart';
import 'logic/sensor_bloc/sensor_event.dart'; // Dibutuhkan untuk memicu fetch data awal
import 'logic/device_control/device_control_bloc.dart';

void main() async {
  // Memastikan binding Flutter siap sebelum melakukan inisialisasi asynchronous
  WidgetsFlutterBinding.ensureInitialized();

  // Memuat variabel lingkungan dari file .env
  await dotenv.load(fileName: ".env");

  // 1. Instansiasi Network Services
  final apiClient = ApiClient(
    baseUrl: NetworkConfig.baseUrl,
    deviceSecretKey: NetworkConfig.deviceSecretKey,
  );

  final socketService = SocketService(socketUrl: NetworkConfig.socketUrl);

  // Jalankan koneksi real-time Socket.io
  // socketService.connect();

  // 2. Instansiasi Repositories
  final authRepository = AuthRepository(apiClient: apiClient);
  final sensorRepository = SensorRepository(
    apiClient: apiClient,
    socketService: socketService,
  );

  runApp(
    MyApp(
      authRepository: authRepository,
      sensorRepository: sensorRepository,
      socketService: socketService,
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final SensorRepository sensorRepository;
  final SocketService socketService;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.sensorRepository,
    required this.socketService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      // Menyediakan repository ke seluruh pohon widget jika dibutuhkan langsung
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<SensorRepository>.value(value: sensorRepository),
      ],
      child: MultiBlocProvider(
        // Inisialisasi ketiga pilar BLoC kita di tingkat global (Root)
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: authRepository,
              socketService: socketService,
            ),
          ),
          BlocProvider<SensorBloc>(
            create: (context) => SensorBloc(sensorRepository: sensorRepository)
              ..add(
                FetchLatestSensorDataRequested(deviceId: 'your_device_id'),
              ), // Otomatis tarik data sensor terakhir dari REST API saat start
          ),
          BlocProvider<DeviceControlBloc>(
            create: (context) =>
                DeviceControlBloc(sensorRepository: sensorRepository),
          ),
        ],
        child: MaterialApp(
          title: 'SmartGrape Monitoring',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          // Untuk sementara kita arahkan ke dummy placeholder, nanti diganti ke LoginScreen / DashboardScreen
          home: const LoginScreen(),
        ),
      ),
    );
  }
}

/// Widget sementara untuk memeriksa apakah aplikasi berhasil berjalan dengan BLoC
class AppGatekeeper extends StatelessWidget {
  const AppGatekeeper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartGrape System Ready'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
              SizedBox(height: 16),
              Text(
                'Arsitektur Data & Logika Berhasil Terhubung!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'ApiClient, Socket.io, AuthBloc, SensorBloc, dan DeviceControlBloc siap digunakan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
