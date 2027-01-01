sealed class TurnstileDialogResult {
  const TurnstileDialogResult();
}

class TurnstileDialogToken extends TurnstileDialogResult {
  const TurnstileDialogToken(this.token);

  final String token;
}

class TurnstileDialogCancelled extends TurnstileDialogResult {
  const TurnstileDialogCancelled();
}

class TurnstileDialogFailed extends TurnstileDialogResult {
  const TurnstileDialogFailed();
}
