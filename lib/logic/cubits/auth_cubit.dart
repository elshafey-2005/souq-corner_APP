import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/user_repository.dart';
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState {
  final User user;
  final Map<String, dynamic>? profile;
  Authenticated(this.user, {this.profile});
  @override
  List<Object?> get props => [user, profile];
}
class Unauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserRepository _userRepository = UserRepository();

  AuthCubit() : super(AuthInitial()) {
    _auth.authStateChanges().listen((user) async {
      if (user == null) {
        emit(Unauthenticated());
      } else {
        // Only fetch if we don't have a profile yet (initial app load)
        if (state is! Authenticated) {
          final profile = await _userRepository.getUserProfile(user.uid);
          emit(Authenticated(user, profile: profile));
        }
      }
    });
  }
  Future<void> login(String email, String password) async {
    try {
      emit(AuthLoading());
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        final profile = await _userRepository.getUserProfile(credential.user!.uid);
        emit(Authenticated(credential.user!, profile: profile));
      }
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'user-not-found') message = 'No user found for that email.';
      else if (e.code == 'wrong-password') message = 'Wrong password provided.';
      else message = e.message ?? message;
      emit(AuthError(message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
  Future<void> register(String email, String password, String name) async {
    try {
      emit(AuthLoading());
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        // We create the profile on Firestore in background
        _userRepository.createUserProfile(credential.user!, name);
        
        // INSTANT ENTRY: Emit authenticated status using the data we already have
        // This avoids the extra fetch delay
        final localProfile = {
          'uid': credential.user!.uid,
          'name': name,
          'email': email,
        };
        emit(Authenticated(credential.user!, profile: localProfile));
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'The password is too weak.';
      } else {
        message = e.message ?? message;
      }
      emit(AuthError(message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
