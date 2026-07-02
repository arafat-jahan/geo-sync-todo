import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geo_sync_todo/features/todo/domain/usecases/sync_todos_usecase.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:flutter/foundation.dart';

class SyncService {
  final SyncTodosUsecase syncTodosUsecase;
  final Connectivity connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isOnline = false;

  SyncService({
    required this.syncTodosUsecase,
    required this.connectivity,
  }) {
    _initialize();
  }

  Future<void> _initialize() async {
    // Check initial connectivity status
    final connectivityResults = await connectivity.checkConnectivity();
    _isOnline = !connectivityResults.contains(ConnectivityResult.none);

    // Listen for connectivity changes
    _connectivitySubscription = connectivity.onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = !results.contains(ConnectivityResult.none);

      if (!wasOnline && _isOnline) {
        // Just came online, trigger sync
        debugPrint('Device came online, triggering sync');
        sync();
      }
    });
  }

  Future<void> sync() async {
    final result = await syncTodosUsecase(NoParams());
    result.fold(
      (failure) {
        debugPrint('Sync failed: ${failure.message}');
      },
      (_) {
        debugPrint('Sync successful');
      },
    );
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
