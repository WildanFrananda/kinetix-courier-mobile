part of 'failure.dart';

@immutable
class AppUpdateRequiredFailure extends Failure {
  const AppUpdateRequiredFailure({this.minimumVersion, this.storeUrl});

  final String? minimumVersion;
  final String? storeUrl;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppUpdateRequiredFailure &&
            other.minimumVersion == minimumVersion &&
            other.storeUrl == storeUrl);
  }

  @override
  int get hashCode => Object.hash(minimumVersion, storeUrl);
}
