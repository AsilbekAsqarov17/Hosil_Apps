/// Domain models for authentication and Telegram linking flows.
class TelegramLinkSession {
  final String token;
  final String deepLink;
  final String botUsername;
  final int expiresInSeconds;

  const TelegramLinkSession({
    required this.token,
    required this.deepLink,
    required this.botUsername,
    required this.expiresInSeconds,
  });

  factory TelegramLinkSession.fromJson(Map<String, dynamic> json) {
    return TelegramLinkSession(
      token: json['token'] as String? ?? '',
      deepLink: json['deepLink'] as String? ?? '',
      botUsername: json['botUsername'] as String? ?? '',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 600,
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'deepLink': deepLink,
    'botUsername': botUsername,
    'expiresInSeconds': expiresInSeconds,
  };
}

class OtpChallenge {
  final String challengeId;
  final int expiresInSeconds;
  final int resendAfterSeconds;

  const OtpChallenge({
    required this.challengeId,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  factory OtpChallenge.fromJson(Map<String, dynamic> json) {
    return OtpChallenge(
      challengeId: json['challengeId'] as String? ?? '',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 180,
      resendAfterSeconds: (json['resendAfterSeconds'] as num?)?.toInt() ?? 60,
    );
  }

  Map<String, dynamic> toJson() => {
    'challengeId': challengeId,
    'expiresInSeconds': expiresInSeconds,
    'resendAfterSeconds': resendAfterSeconds,
  };
}
