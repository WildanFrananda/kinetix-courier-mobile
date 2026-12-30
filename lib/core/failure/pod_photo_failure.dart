part of 'failure.dart';

enum PodPhotoFailureReason {
  uploadFailed,
  cameraUnavailable,
  notJpeg,
  signatureInvalid,
}

@immutable
class PodPhotoFailure extends Failure {
  const PodPhotoFailure({this.reason = PodPhotoFailureReason.uploadFailed});

  final PodPhotoFailureReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PodPhotoFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
