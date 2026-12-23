import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityState {
  final bool isOnline;

  const ConnectivityState({required this.isOnline});

  ConnectivityState copyWith({bool? isOnline}) {
    return ConnectivityState(isOnline: isOnline ?? this.isOnline);
  }
}

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  ConnectivityNotifier() : super(const ConnectivityState(isOnline: true)) {
    _init();
  }

  ConnectivityNotifier.fixed(bool isOnline)
      : super(ConnectivityState(isOnline: isOnline));

  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<void> _init() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _updateFromResults(results);
      _sub = Connectivity().onConnectivityChanged.listen(_updateFromResults);
    } catch (_) {
      state = state.copyWith(isOnline: true);
    }
  }

  void _updateFromResults(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    state = state.copyWith(isOnline: online);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
  return ConnectivityNotifier();
});
