import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// حالة الاتصال كما يراها التطبيق: متصل / غير متصل.
abstract class ConnectivityService {
  Stream<bool> onStatusChange();

  Future<bool> isOnline();
}

class PluginConnectivityService implements ConnectivityService {
  PluginConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  @override
  Stream<bool> onStatusChange() async* {
    yield await isOnline();
    yield* _connectivity.onConnectivityChanged.map(_hasNetwork);
  }
}

/// حالة الاتصال الحالية. true = يوجد اتصال.
final connectivityProvider = StreamProvider<bool>(
  (ref) => ref.watch(connectivityServiceProvider).onStatusChange(),
);
