import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

/// Monitors whether the device has an available network connection.

class NetworkService extends ChangeNotifier with WidgetsBindingObserver {
  NetworkService._();
  static final NetworkService instance = NetworkService._();
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isOffline = true;
  bool _isInitialized = false;
  bool _isDisposed = false;

  /// True when the device has no available network interface.
  bool get isOffline => _isOffline;

  /// Starts monitoring connectivity and performs an initial status check. Safe to call more than once; subsequent calls do not create duplicate stream subscriptions.
  
  Future<void> initialize() async {
    if (_isDisposed || _isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addObserver(this);

    // Listen first so a network change cannot be missed while the initial connectivity check is running.
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityResults,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('NetworkService connectivity stream error: $error');
      },
    );

    await refresh();
  }

  /// Re-checks the current network status. Call this when the app resumes, or after a network-related operation fails and the UI needs a fresh connectivity snapshot.
  Future<void> refresh() async {
    if (_isDisposed) return;

    try {
      final results = await _connectivity.checkConnectivity();
      _handleConnectivityResults(results);
    } catch (error) {
      // Keep the last known state if the platform check fails. A plugin error should not incorrectly tell the learner that they are offline.
      debugPrint('NetworkService connectivity check failed: $error');
    }
  }

  void _handleConnectivityResults(List<ConnectivityResult> results) {
    if (_isDisposed) return;

    final hasNetwork = results.any(
      (result) => result != ConnectivityResult.none,
    );
    final nextOffline = !hasNetwork;

    if (_isOffline == nextOffline) return;

    _isOffline = nextOffline;
    notifyListeners();
  }

  /// Android may stop delivering connectivity changes while the app is in
  /// the background. Refresh the status whenever the app returns to foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refresh());
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_connectivitySubscription?.cancel());
    super.dispose();
  }
}
