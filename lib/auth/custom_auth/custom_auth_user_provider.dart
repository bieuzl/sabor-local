import 'package:rxdart/rxdart.dart';

import 'custom_auth_manager.dart';

class LoginAuthUser {
  LoginAuthUser({required this.loggedIn, this.uid});

  bool loggedIn;
  String? uid;
}

/// Generates a stream of the authenticated user.
BehaviorSubject<LoginAuthUser> loginAuthUserSubject =
    BehaviorSubject.seeded(LoginAuthUser(loggedIn: false));
Stream<LoginAuthUser> loginAuthUserStream() =>
    loginAuthUserSubject.asBroadcastStream().map((user) => currentUser = user);
