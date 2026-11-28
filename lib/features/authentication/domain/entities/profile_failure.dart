import 'package:equatable/equatable.dart';

enum ProfileFailureCode {
  configurationRequired,
  unauthenticated,
  permissionDenied,
  network,
  unknown,
}

class ProfileFailure extends Equatable implements Exception {
  const ProfileFailure(this.code);

  final ProfileFailureCode code;

  @override
  List<Object?> get props => [code];
}
