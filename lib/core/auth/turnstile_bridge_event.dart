sealed class TurnstileBridgeEvent {
  const TurnstileBridgeEvent();
}

class TurnstileTokenReceived extends TurnstileBridgeEvent {
  const TurnstileTokenReceived(this.token);

  final String token;
}

class TurnstileChallengeFailed extends TurnstileBridgeEvent {
  const TurnstileChallengeFailed();
}

class TurnstileBridgeIgnored extends TurnstileBridgeEvent {
  const TurnstileBridgeIgnored();
}
