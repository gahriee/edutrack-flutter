import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/attendance_repository.dart';
import '../providers/providers.dart';

class SettingsViewModel extends AsyncNotifier<void> {
  late final AttendanceRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(repositoryProvider);
  }

  Future<void> importExcelData(List<int> bytes) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.importExcelData(bytes));
  }
}
