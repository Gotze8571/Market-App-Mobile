import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/auth_exception.dart';
import '../../domain/usecases/login_query.dart';
import '../../domain/usecases/signup_command.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginQuery loginQuery;
  final SignupCommand signupCommand;

  AuthBloc({
    required this.loginQuery,
    required this.signupCommand,
  }) : super(AuthInitial()) {
    on<LoginSubmitted>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await loginQuery.execute(event.email, event.password);
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthError(_messageFor(e)));
      }
    });

    on<SignupSubmitted>((event, emit) async {
      emit(AuthLoading());
      try {
        await signupCommand.execute(event.user);
        emit(SignupSuccess());
      } catch (e) {
        emit(AuthError(_messageFor(e)));
      }
    });  }

  static String _messageFor(Object error) {
    if (error is AuthException) return error.message;
    return 'Something went wrong. Please try again.';
  }
}
