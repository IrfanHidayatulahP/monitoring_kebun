import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/network/socket_service.dart';
import '../../data/models/users_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final SocketService socketService;

  AuthBloc({required this.authRepository, required this.socketService})
    : super(AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<FetchAllUsersRequested>(_onFetchAllUsers);
    on<AddUserRequested>(_onAddUser);
    on<UpdateUsernameRequested>(_onUpdateUsername);
    on<DeleteUserRequested>(_onDeleteUser);
    on<UpdateOwnProfileRequested>(_onUpdateOwnProfile);
    on<UpdateOwnPasswordRequested>(_onUpdateOwnPassword);
    on<UpdateUserRoleRequested>(_onUpdateUserRole);
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await authRepository.login(
        username: event.username,
        password: event.password,
      );
      final String token = result['token'];
      final UserModel userModel = result['user'];

      socketService.connect(token);
      emit(AuthAuthenticated(token: token, user: userModel));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// 1. AMBIL SEMUA USER FROM DB
  Future<void> _onFetchAllUsers(
    FetchAllUsersRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        final users = await authRepository.getAllUsers(currentState.token);
        emit(currentState.copyWith(usersList: users, actionMessage: null));
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  /// 2. TAMBAH USER (REGISTER)
  Future<void> _onAddUser(
    AddUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        final message = await authRepository.register(
          superadminToken: currentState.token,
          username: event.username,
          password: event.password,
          role: event.role,
        );
        // Refresh data setelah sukses tambah data
        final updatedUsers = await authRepository.getAllUsers(
          currentState.token,
        );
        emit(
          currentState.copyWith(
            usersList: updatedUsers,
            actionMessage: message,
          ),
        );
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  /// 3. UPDATE USERNAME
  Future<void> _onUpdateUsername(
    UpdateUsernameRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        final message = await authRepository.updateUsername(
          superadminToken: currentState.token,
          username: event.oldUsername,
          newUsername: event.newUsername,
        );
        final updatedUsers = await authRepository.getAllUsers(
          currentState.token,
        );
        emit(
          currentState.copyWith(
            usersList: updatedUsers,
            actionMessage: message,
          ),
        );
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  /// 4. DELETE USER
  Future<void> _onDeleteUser(
    DeleteUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        final message = await authRepository.deleteAccount(
          superadminToken: currentState.token,
          username: event.username,
        );
        final updatedUsers = await authRepository.getAllUsers(
          currentState.token,
        );
        emit(
          currentState.copyWith(
            usersList: updatedUsers,
            actionMessage: message,
          ),
        );
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  Future<void> _onUpdateOwnProfile(
    UpdateOwnProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        emit(AuthLoading());

        final message = await authRepository.updateUsername(
          superadminToken: currentState.token,
          username: event.oldUsername,
          newUsername: event.newUsername,
        );

        final updatedCurrentUser = UserModel(
          id: currentState.user.id,
          username: event.newUsername,
          role: currentState.user.role,
          fcmToken: currentState.user.fcmToken,
        );

        List<UserModel> updatedList = currentState.usersList;
        if (currentState.user.role == 'superadmin') {
          updatedList = await authRepository.getAllUsers(currentState.token);
        }

        emit(
          AuthAuthenticated(
            token: currentState.token,
            user: updatedCurrentUser,
            usersList: updatedList,
            actionMessage: message,
          ),
        );
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
        emit(currentState);
      }
    }
  }

  Future<void> _onUpdateOwnPassword(
    UpdateOwnPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        emit(AuthLoading());

        final message = await authRepository.resetPassword(
          superadminToken: currentState.token,
          username: event.username,
          newPassword: event.newPassword,
        );

        emit(currentState.copyWith(actionMessage: message));
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
        emit(currentState);
      }
    }
  }

  Future<void> _onUpdateUserRole(
    UpdateUserRoleRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      try {
        emit(AuthLoading()); // Beri indikasi loading ke UI

        // Memanggil fungsi updateRole (Nomor 5 di AuthRepository Anda)
        final message = await authRepository.updateRole(
          superadminToken: currentState.token,
          username: event.username,
          newRole: event.newRole,
        );

        // Refresh list user dari server agar data di UI ikut terupdate
        final updatedUsers = await authRepository.getAllUsers(
          currentState.token,
        );

        emit(
          currentState.copyWith(
            usersList: updatedUsers,
            actionMessage: message,
          ),
        );
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
        emit(currentState); // Recovery state agar UI tidak blank
      }
    }
  }

  void _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) {
    socketService.disconnect();
    emit(AuthInitial());
  }
}
