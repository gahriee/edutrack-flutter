import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/attendance_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/class_detail_viewmodel.dart';
import '../viewmodels/section_detail_viewmodel.dart';
import '../viewmodels/students_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';

// --- Repository ---
final repositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});

// --- Auth ---
final authProvider = AsyncNotifierProvider<AuthViewModel, Professor?>(AuthViewModel.new);

// --- Data Streams ---

final classesProvider = StreamProvider.autoDispose<List<SchoolClass>>((ref) {
  final authState = ref.watch(authProvider);
  final professor = authState.value;
  if (professor == null) return const Stream.empty();
  
  final repo = ref.watch(repositoryProvider);
  return repo.classesStream(professor.id);
});

final sectionsProvider = StreamProvider.autoDispose.family<List<Section>, String>((ref, classId) {
  final authState = ref.watch(authProvider);
  if (authState.value == null) return const Stream.empty();
  
  final repo = ref.watch(repositoryProvider);
  return repo.sectionsStream(classId);
});

final studentsProvider = StreamProvider.autoDispose<List<Student>>((ref) {
  final authState = ref.watch(authProvider);
  final professor = authState.value;
  if (professor == null) return const Stream.empty();
  
  final repo = ref.watch(repositoryProvider);
  return repo.studentsStream(professor.id);
});

final attendanceProvider = StreamProvider.autoDispose.family<AttendanceSession, AttendanceQuery>((ref, query) {
  final authState = ref.watch(authProvider);
  if (authState.value == null) return const Stream.empty();
  
  final repo = ref.watch(repositoryProvider);
  return repo.attendanceStream(query.sectionId, query.date);
});

// --- ViewModels ---

final dashboardViewModelProvider = Provider<DashboardViewModel>((ref) {
  final repo = ref.watch(repositoryProvider);
  return DashboardViewModel(repo);
});

final classDetailViewModelProvider = Provider<ClassDetailViewModel>((ref) {
  final repo = ref.watch(repositoryProvider);
  return ClassDetailViewModel(repo);
});

final sectionDetailViewModelProvider = NotifierProvider.autoDispose<SectionDetailViewModel, DateTime>(SectionDetailViewModel.new);

final studentsViewModelProvider = NotifierProvider.autoDispose<StudentsViewModel, String>(StudentsViewModel.new);

final settingsViewModelProvider = AsyncNotifierProvider.autoDispose<SettingsViewModel, void>(SettingsViewModel.new);
