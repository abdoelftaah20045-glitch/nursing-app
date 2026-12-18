import 'dart:async';

import 'package:nursing_app/core/connectivity/connectivity_service.dart';

class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({bool online = true}) {
    _online = online;
  }

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool _online = true;

  @override
  Future<bool> isOnline() async => _online;

  @override
  Stream<bool> onStatusChange() async* {
    yield _online;
    yield* _controller.stream;
  }

  void setOnline(bool online) {
    _online = online;
    if (!_controller.isClosed) _controller.add(online);
  }

  Future<void> dispose() => _controller.close();
}
