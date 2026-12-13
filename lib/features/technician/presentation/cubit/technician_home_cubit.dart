import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/models/request_model.dart';
import 'package:salahly/core/models/technician_model.dart';
import '../../data/technician_repository.dart';

bool _isToday(DateTime d) {
  final n = DateTime.now();
  return d.year == n.year && d.month == n.month && d.day == n.day;
}

class TechnicianHomeState {
  const TechnicianHomeState({
    this.tech,
    this.incoming = const [],
    this.jobs = const [],
    this.loading = true,
    this.error,
  });
  final TechnicianModel? tech;
  final List<RequestModel> incoming;
  final List<RequestModel> jobs;
  final bool loading;
  final String? error;

  bool get online => tech?.isOnline ?? false;

  /// طلبات اليوم + أي طلب لسه شغال.
  List<RequestModel> get todayJobs => jobs.where((j) {
        final active = j.status != RequestStatus.completed &&
            j.status != RequestStatus.cancelled;
        return active || _isToday(j.createdAt ?? DateTime.now());
      }).toList();

  num get todayEarnings => jobs
      .where((j) =>
          j.status == RequestStatus.completed &&
          j.completedAt != null &&
          _isToday(j.completedAt!))
      .fold<num>(0, (s, j) => s + (j.finalPrice ?? 0));

  TechnicianHomeState copyWith({
    TechnicianModel? tech,
    List<RequestModel>? incoming,
    List<RequestModel>? jobs,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      TechnicianHomeState(
        tech: tech ?? this.tech,
        incoming: incoming ?? this.incoming,
        jobs: jobs ?? this.jobs,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

class TechnicianHomeCubit extends Cubit<TechnicianHomeState> {
  TechnicianHomeCubit(this._repo, this.uid) : super(const TechnicianHomeState()) {
    _subs.addAll([
      _repo.watchTechnician(uid).listen(
          (t) => _set(state.copyWith(tech: t, loading: false, clearError: true)),
          onError: _onError),
      _repo.watchIncoming(uid).listen((l) => _set(state.copyWith(incoming: l)),
          onError: _onError),
      _repo.watchJobs(uid).listen((l) => _set(state.copyWith(jobs: l)),
          onError: _onError),
    ]);
  }

  final TechnicianRepository _repo;
  final String uid;
  final _subs = <StreamSubscription>[];

  void _set(TechnicianHomeState s) {
    if (!isClosed) emit(s);
  }

  void _onError(Object e, [StackTrace? st]) {
    final denied = e is FirebaseException && e.code == 'permission-denied';
    _set(state.copyWith(
      loading: false,
      error: denied ? 'مفيش صلاحية لتنفيذ العملية دي' : 'حصل خطأ، حاول تاني',
    ));
  }

  Future<void> setOnline(bool value) async {
    try {
      await _repo.setOnline(uid, value);
    } catch (e) {
      _onError(e);
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}