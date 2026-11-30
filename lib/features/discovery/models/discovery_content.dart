enum DiscoveryLanguage { english, tamil, tanglish }

extension DiscoveryLanguageLabel on DiscoveryLanguage {
  String get label => switch (this) {
    DiscoveryLanguage.english => 'English',
    DiscoveryLanguage.tamil => 'தமிழ்',
    DiscoveryLanguage.tanglish => 'Tanglish',
  };
}

class LocalizedText {
  const LocalizedText({
    required this.english,
    required this.tamil,
    required this.tanglish,
  });

  final String english;
  final String tamil;
  final String tanglish;

  String forLanguage(DiscoveryLanguage language) => switch (language) {
    DiscoveryLanguage.english => english,
    DiscoveryLanguage.tamil => tamil,
    DiscoveryLanguage.tanglish => tanglish,
  };
}

class DiscoveryChoice {
  const DiscoveryChoice({
    required this.id,
    required this.label,
    required this.isCorrect,
  });

  final String id;
  final LocalizedText label;
  final bool isCorrect;
}

class DiscoveryTopicContent {
  DiscoveryTopicContent({
    required this.topic,
    required this.sourceName,
    required this.sourceUrl,
    required this.welcome,
    required this.fact,
    required this.openingQuestion,
    required this.peerQuestion,
    required this.explanationHeading,
    required this.rotationExplanation,
    required this.revolutionExplanation,
    required this.solarDayExplanation,
    required this.conceptQuestion,
    required List<DiscoveryChoice> conceptChoices,
    required this.conceptCorrectFeedback,
    required this.conceptGentleFeedback,
    required this.challengeQuestion,
    required List<DiscoveryChoice> challengeChoices,
    required this.challengeCorrectFeedback,
    required this.challengeGentleFeedback,
    required this.summaryHeading,
  }) : conceptChoices = List.unmodifiable(conceptChoices),
       challengeChoices = List.unmodifiable(challengeChoices);

  final String topic;
  final String sourceName;
  final String sourceUrl;
  final LocalizedText welcome;
  final LocalizedText fact;
  final LocalizedText openingQuestion;
  final LocalizedText peerQuestion;
  final LocalizedText explanationHeading;
  final LocalizedText rotationExplanation;
  final LocalizedText revolutionExplanation;
  final LocalizedText solarDayExplanation;
  final LocalizedText conceptQuestion;
  final List<DiscoveryChoice> conceptChoices;
  final LocalizedText conceptCorrectFeedback;
  final LocalizedText conceptGentleFeedback;
  final LocalizedText challengeQuestion;
  final List<DiscoveryChoice> challengeChoices;
  final LocalizedText challengeCorrectFeedback;
  final LocalizedText challengeGentleFeedback;
  final LocalizedText summaryHeading;
}
