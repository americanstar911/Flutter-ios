import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  // Fake login: waits 2 seconds like a real server request.
  Future<void> login(String email, String password) async {
    emit(const AuthLoading());

    await Future.delayed(const Duration(seconds: 2));

    if (email == 'student@narxoz.kz' && password == '123456') {
      final username = email.split('@')[0];
      emit(AuthSuccess(username: username, email: email));
    } else {
      emit(const AuthError('Wrong email or password'));
    }
  }
}
