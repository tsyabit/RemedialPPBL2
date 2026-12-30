import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';

class JobFinderState extends ChangeNotifier {
  JobFinderState(this.local) : api = ApiService(local);
  final LocalStore local;
  final ApiService api;
  final connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _retry;

  User? user;
  bool ready = false, dark = false, network = true, busy = false;
  bool _syncAgain = false;
  String? syncError;
  DateTime? lastSync;
  List<Lowongan> jobs = [];
  List<Lamaran> applications = [];
  bool get offline => !network || syncError != null;

  Future<void> initialize() async {
    dark = await local.getDark();
    final session = await local.getSession();
    if (session != null) {
      user = User.fromJson(session['user'] as Json);
      await _readCache();
    }
    network = _connected(await connectivity.checkConnectivity());
    _subscription = connectivity.onConnectivityChanged.listen((results) {
      network = _connected(results);
      notifyListeners();
      if (network && user != null) unawaited(sync());
    });
    _retry = Timer.periodic(const Duration(seconds: 15), (_) {
      if (network && syncError != null && user != null) unawaited(sync());
    });
    ready = true;
    notifyListeners();
    if (user != null) unawaited(sync());
  }

  bool _connected(List<ConnectivityResult> values) =>
      values.any((value) => value != ConnectivityResult.none);

  Future<void> _readCache() async {
    final id = user!.id;
    jobs = (await local.readList('lowongan')).map(Lowongan.fromJson).toList();
    applications = (await local.readList('lamaran:$id'))
        .map(Lamaran.fromJson)
        .toList();
    lastSync = DateTime.tryParse(await local.getSync(id) ?? '');
  }

  Future<void> toggleTheme() async {
    dark = !dark;
    notifyListeners();
    await local.setDark(dark);
  }

  Future<void> _clearSession() async {
    await local.clearSession(user!);
    user = null;
    applications = [];
    lastSync = null;
    syncError = null;
    notifyListeners();
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool protected = false,
  }) async {
    if (busy) throw const ApiError(-1, 'Tunggu sampai proses selesai.');
    busy = true;
    notifyListeners();
    try {
      await action();
    } on ApiError catch (error) {
      if (protected && error.code == 401 && user != null) await _clearSession();
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
      if (_syncAgain) {
        _syncAgain = false;
        if (user != null && network) unawaited(sync());
      }
    }
  }

  Future<void> register(Json body) => _run(() => api.register(body));

  Future<void> login(Json body) async {
    await _run(() async {
      final result = await api.login(body);
      final account = User.fromJson(result['user'] as Json);
      final token = result['token'] as String;
      await local.saveSession(token, account);
      user = account;
      await _readCache();
    });
    unawaited(sync());
  }

  Future<void> logout() => _run(() async {
    try {
      if (network) await api.logout();
    } finally {
      if (user != null) await _clearSession();
    }
  }, protected: true);

  Future<void> sync() async {
    if (user == null || !network) return;
    if (busy) {
      _syncAgain = true;
      return;
    }
    try {
      await _run(_sync, protected: true);
    } on ApiError catch (error) {
      if (user != null) syncError = error.message;
      notifyListeners();
      if (error.code == 401) {
        notice = error.message;
        notifyListeners();
      }
    } catch (_) {
      syncError = 'Gagal membaca data dari server atau penyimpanan lokal.';
      notifyListeners();
    }
  }

  String? notice;
  Future<void> _sync() async {
    final account = user!;
    final freshJobs = await api.lowongan();
    await local.saveList('lowongan', freshJobs.map((job) => job.toJson()));
    jobs = freshJobs;
    final fetched = await api.lamaran();
    final freshApplications = account.isAdmin
        ? fetched
        : fetched.where((item) => item.userId == account.id).toList();
    await local.saveList(
      'lamaran:${account.id}',
      freshApplications.map((item) => item.toJson()),
    );
    applications = freshApplications;
    final now = DateTime.now();
    await local.saveSync(account.id, now);
    lastSync = now;
    syncError = null;
  }

  Future<Lowongan> detail(Lowongan cached) async {
    if (!network) return cached;
    try {
      return await api.detail(cached.id);
    } on ApiError catch (error) {
      if (error.code == 0) return cached;
      rethrow;
    }
  }

  Future<List<Lowongan>> search(String term) => api.lowongan(search: term);

  Future<void> mutate(Future<void> Function() operation) async {
    if (!network)
      throw const ApiError(0, 'Perubahan hanya dapat dilakukan saat online');
    await _run(() async {
      try {
        await operation();
      } on ApiError catch (error) {
        if (error.code == 0) {
          syncError = error.message;
          throw const ApiError(
            0,
            'Perubahan hanya dapat dilakukan saat online',
          );
        }
        rethrow;
      }
      try {
        await _sync();
      } on ApiError catch (error) {
        if (error.code == 401) rethrow;
        syncError = error.message;
      } catch (_) {
        syncError = 'Perubahan tersimpan di server. Sinkronisasi lokal gagal.';
      }
    }, protected: true);
  }

  Future<void> saveJob(Json body, int? id) =>
      mutate(() => api.saveLowongan(body, id));
  Future<void> deleteJob(int id) => mutate(() => api.deleteLowongan(id));
  Future<void> saveApplication(
    int? id,
    int jobId,
    String description,
    PlatformFile? cv,
  ) => mutate(() => api.saveLamaran(id, jobId, description, cv));
  Future<void> deleteApplication(int id) => mutate(() => api.deleteLamaran(id));

  @override
  void dispose() {
    _subscription?.cancel();
    _retry?.cancel();
    super.dispose();
  }
}
