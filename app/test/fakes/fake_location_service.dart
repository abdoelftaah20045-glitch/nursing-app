import 'package:nursing_app/core/services/location_service.dart';

class FakeLocationService implements LocationService {
  FakeLocationService({this.position, this.failureKind});

  DevicePosition? position;
  String? failureKind;
  int calls = 0;

  @override
  Future<DevicePosition?> currentPosition() async {
    calls += 1;
    if (failureKind != null) throw LocationFailure(kind: failureKind);
    return position;
  }
}
