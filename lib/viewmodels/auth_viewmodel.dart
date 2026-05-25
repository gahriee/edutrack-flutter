import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/attendance_repository.dart';
import '../providers/providers.dart';

class AuthViewModel extends AsyncNotifier<Professor?> {
  late final AttendanceRepository _repository;
  StreamSubscription? _sub;

  @override
  FutureOr<Professor?> build() async {
    _repository = ref.watch(repositoryProvider);
    
    _sub = _repository.authStateChanges().listen((user) async {
      if (user == null) {
        state = const AsyncValue.data(null);
      } else {
        try {
          state = const AsyncValue.loading();
          final prof = await _repository.currentProfessor();
          state = AsyncValue.data(prof);
        } catch (e, st) {
          state = AsyncValue.error(e, st);
        }
      }
    });

    ref.onDispose(() {
      _sub?.cancel();
    });

    return _repository.currentProfessor();
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final prof = await _repository.login(email, password);
      state = AsyncValue.data(prof);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final prof = await _repository.register(name, email, password);
      state = AsyncValue.data(prof);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final prof = await _repository.signInWithGoogle();
      state = AsyncValue.data(prof);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _repository.logout();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
