import '../models/nurse_public_profile.dart';

class PublicProfileFailure implements Exception {
  const PublicProfileFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'PublicProfileFailure(${detail ?? ''})';
}

/// بروفايل مقدّم الخدمة كما يراه المريض. كل البيانات عامة أو مجمّعة.
abstract class PublicProfileRepository {
  Future<NursePublicProfile?> fetch(String providerId);
}
