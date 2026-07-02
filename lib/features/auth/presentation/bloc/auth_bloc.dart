import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/login_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/register_usecase.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_event.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final GetCurrentUserUsecase getCurrentUserUsecase;

  AuthBloc({
    required this.loginUsecase,
    required this.registerUsecase,
    required this.getCurrentUserUsecase,
  }) : super(AuthInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<AuthCheckStatus>(_onAuthCheckStatus);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await loginUsecase(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await registerUsecase(
      RegisterParams(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
      ),
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onAuthCheckStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await getCurrentUserUsecase(NoParams());
      result.fold(
        (failure) => emit(AuthUnauthenticated()),
        (user) => emit(AuthSuccess(user)),
      );
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }
}
