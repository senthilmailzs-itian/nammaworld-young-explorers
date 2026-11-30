import '../models/discovery_content.dart';

class DiscoveryContentBank {
  const DiscoveryContentBank();

  DiscoveryTopicContent? forTopic(String topic) {
    if (topic.trim().toLowerCase() == 'space') {
      return venus;
    }
    return null;
  }

  static final DiscoveryTopicContent venus = DiscoveryTopicContent(
    topic: 'Space',
    sourceName: 'NASA Goddard NSSDCA Venus Fact Sheet',
    sourceUrl: 'https://nssdc.gsfc.nasa.gov/planetary/factsheet/venusfact.html',
    welcome: const LocalizedText(
      english:
          "Welcome, explorers! I'm your AI Discovery Guide. "
          'This is a prepared demo guide, not live AI. Everyone gets a turn. '
          "Let's explore Venus together.",
      tamil:
          'வரவேற்கிறோம், ஆராய்ச்சியாளர்களே! நான் உங்கள் AI கண்டுபிடிப்பு '
          'வழிகாட்டி. இது முன்கூட்டியே தயாரிக்கப்பட்ட demo; நேரடி AI அல்ல. '
          'அனைவருக்கும் ஒரு முறை பேச வாய்ப்பு கிடைக்கும். வெள்ளியை ஆராய்வோம்.',
      tanglish:
          'Welcome, explorers! Naan unga AI Discovery Guide. Idhu prepared '
          'demo; live AI illa. Ellaarukkum turn kidaikkum. Venus-ai explore '
          'pannalaam.',
    ),
    fact: const LocalizedText(
      english:
          'Venus takes about 243 Earth days to spin once relative to distant '
          'stars. It takes about 225 Earth days to travel around the Sun.',
      tamil:
          'தொலைவில் உள்ள நட்சத்திரங்களை ஒப்பிடும்போது, வெள்ளி ஒருமுறை '
          'சுழல சுமார் 243 பூமி நாட்கள் ஆகும். சூரியனை ஒருமுறை சுற்ற சுமார் '
          '225 பூமி நாட்கள் ஆகும்.',
      tanglish:
          'Dhoorathula irukkira stars-ai compare pannumbodhu, Venus oru murai '
          'rotate aaga sumaar 243 Earth days aagum. Sun-ai oru murai orbit '
          'panna sumaar 225 Earth days aagum.',
    ),
    openingQuestion: const LocalizedText(
      english:
          'Did you know Venus takes longer to rotate once relative to distant '
          'stars than to travel around the Sun? Why do you think that happens?',
      tamil:
          'தொலைவில் உள்ள நட்சத்திரங்களை ஒப்பிடும்போது, வெள்ளி ஒருமுறை '
          'சுழல எடுக்கும் நேரம், சூரியனைச் சுற்ற எடுக்கும் நேரத்தைவிட '
          'அதிகம் என்பது தெரியுமா? ஏன் அப்படி இருக்கும் என்று நினைக்கிறீர்கள்?',
      tanglish:
          'Dhoorathula irukkira stars-ai compare pannumbodhu, Venus oru murai '
          'rotate aaga edukka time, Sun-ai orbit panna edukka time-ai vida '
          'adhigam. Idhu yen nadakkum-nu ninaikkireenga?',
    ),
    peerQuestion: const LocalizedText(
      english: "What do you think about {nickname}'s idea?",
      tamil: '{nickname} சொன்ன கருத்தைப் பற்றி நீங்கள் என்ன நினைக்கிறீர்கள்?',
      tanglish: '{nickname} sonna idea pathi neenga enna ninaikkireenga?',
    ),
    explanationHeading: const LocalizedText(
      english: 'Two kinds of motion—and one more kind of day',
      tamil: 'இரண்டு வகை இயக்கங்கள்—மேலும் ஒரு வகை நாள்',
      tanglish: 'Rendu vidhamaana movement—innoru vidhamaana day',
    ),
    rotationExplanation: const LocalizedText(
      english:
          'Rotation means spinning around an axis. Venus takes about 243 '
          'Earth days for one rotation relative to distant stars.',
      tamil:
          'Rotation என்றால் ஓர் அச்சைச் சுற்றிச் சுழல்வது. தொலைவில் உள்ள '
          'நட்சத்திரங்களை ஒப்பிடும்போது, வெள்ளி ஒருமுறை சுழல சுமார் 243 '
          'பூமி நாட்கள் ஆகும்.',
      tanglish:
          'Rotation-na oru axis-ai sutri spin aaguradhu. Dhoorathula irukkira '
          'stars-ai compare pannumbodhu, Venus oru murai rotate aaga sumaar '
          '243 Earth days aagum.',
    ),
    revolutionExplanation: const LocalizedText(
      english:
          'Revolution means travelling around the Sun. Venus takes about 225 '
          'Earth days for one orbit.',
      tamil:
          'Revolution என்றால் சூரியனைச் சுற்றிப் பயணம் செய்வது. வெள்ளி '
          'சூரியனை ஒருமுறை சுற்ற சுமார் 225 பூமி நாட்கள் ஆகும்.',
      tanglish:
          'Revolution-na Sun-ai sutri travel pannuradhu. Venus oru orbit '
          'mudikka sumaar 225 Earth days aagum.',
    ),
    solarDayExplanation: const LocalizedText(
      english:
          'A Venus solar day—from one noon to the next—is about 117 Earth '
          'days. A solar day is a different measurement from a spin relative '
          'to distant stars.',
      tamil:
          'வெள்ளியில் ஒரு நண்பகலிலிருந்து அடுத்த நண்பகல்வரை உள்ள solar day '
          'சுமார் 117 பூமி நாட்கள். இது தொலைவில் உள்ள நட்சத்திரங்களை '
          'ஒப்பிட்டு அளக்கும் சுழற்சி நேரத்திலிருந்து வேறுபட்ட அளவீடு.',
      tanglish:
          'Venus-la oru noon-il irundhu adutha noon varaikkum irukkira solar '
          'day sumaar 117 Earth days. Idhu dhoorathula irukkira stars-ai '
          'compare panni alakkira rotation time-kku vera measurement.',
    ),
    conceptQuestion: const LocalizedText(
      english: 'Which one describes rotation?',
      tamil: 'Rotation எதைக் குறிக்கிறது?',
      tanglish: 'Rotation edhai describe pannudhu?',
    ),
    conceptChoices: [
      DiscoveryChoice(
        id: 'spin',
        label: LocalizedText(
          english: 'Spinning around an axis',
          tamil: 'ஓர் அச்சைச் சுற்றிச் சுழல்வது',
          tanglish: 'Oru axis-ai sutri spin aaguradhu',
        ),
        isCorrect: true,
      ),
      DiscoveryChoice(
        id: 'orbit',
        label: LocalizedText(
          english: 'Travelling around the Sun',
          tamil: 'சூரியனைச் சுற்றிப் பயணம் செய்வது',
          tanglish: 'Sun-ai sutri travel pannuradhu',
        ),
        isCorrect: false,
      ),
      DiscoveryChoice(
        id: 'unsure',
        label: LocalizedText(
          english: 'Not sure yet',
          tamil: 'இன்னும் உறுதியாகத் தெரியவில்லை',
          tanglish: 'Innum sure-a theriyala',
        ),
        isCorrect: false,
      ),
    ],
    conceptCorrectFeedback: const LocalizedText(
      english:
          'Yes! Rotation is a spin around an axis. Travelling around the Sun '
          'is revolution.',
      tamil:
          'சரி! Rotation என்பது ஓர் அச்சைச் சுற்றிச் சுழல்வது. சூரியனைச் '
          'சுற்றிப் பயணம் செய்வது Revolution.',
      tanglish:
          'Correct! Rotation-na oru axis-ai sutri spin aaguradhu. Sun-ai sutri '
          'travel pannuradhu Revolution.',
    ),
    conceptGentleFeedback: const LocalizedText(
      english:
          "Good thinking—these ideas are easy to mix up. Rotation is a spin "
          'around an axis; travelling around the Sun is revolution.',
      tamil:
          'நல்ல முயற்சி—இந்த இரண்டு கருத்துகளைக் குழப்புவது இயல்புதான். '
          'Rotation என்பது ஓர் அச்சைச் சுற்றிச் சுழல்வது; சூரியனைச் சுற்றிப் '
          'பயணம் செய்வது Revolution.',
      tanglish:
          'Good try—indha rendu ideas-ai mix pannradhu easy. Rotation-na oru '
          'axis-ai sutri spin aaguradhu; Sun-ai sutri travel pannuradhu '
          'Revolution.',
    ),
    challengeQuestion: const LocalizedText(
      english:
          'As a group, which takes longer on Venus: one spin relative to '
          'distant stars (about 243 days), or one trip around the Sun '
          '(about 225 days)?',
      tamil:
          'குழுவாகச் சேர்ந்து சொல்லுங்கள்: வெள்ளியில் எது அதிக நேரம் எடுக்கும்? '
          'தொலைவில் உள்ள நட்சத்திரங்களை ஒப்பிட்டு ஒருமுறை சுழல்வதா '
          '(சுமார் 243 நாட்கள்), அல்லது சூரியனை ஒருமுறை சுற்றுவதா '
          '(சுமார் 225 நாட்கள்)?',
      tanglish:
          'Group-a sollunga: Venus-la edhukku adhiga time aagum? Dhoorathula '
          'irukkira stars-ai compare panni oru murai rotate aaguradha '
          '(sumaar 243 days), illa Sun-ai oru murai orbit pannuradha '
          '(sumaar 225 days)?',
    ),
    challengeChoices: [
      DiscoveryChoice(
        id: 'rotation',
        label: LocalizedText(
          english: 'The spin relative to distant stars — about 243 days',
          tamil: 'நட்சத்திரங்களை ஒப்பிட்ட சுழற்சி — சுமார் 243 நாட்கள்',
          tanglish: 'Stars-ai compare panna rotation — sumaar 243 days',
        ),
        isCorrect: true,
      ),
      DiscoveryChoice(
        id: 'orbit',
        label: LocalizedText(
          english: 'The orbit around the Sun — about 225 days',
          tamil: 'சூரியனைச் சுற்றும் பாதை — சுமார் 225 நாட்கள்',
          tanglish: 'Sun-ai sutri orbit — sumaar 225 days',
        ),
        isCorrect: false,
      ),
    ],
    challengeCorrectFeedback: const LocalizedText(
      english:
          'You found it! About 243 days is longer than about 225 days. '
          'Venus spins very slowly.',
      tamil:
          'சரியாகக் கண்டுபிடித்தீர்கள்! சுமார் 243 நாட்கள் என்பது 225 '
          'நாட்களைவிட அதிகம். வெள்ளி மிகவும் மெதுவாகச் சுழல்கிறது.',
      tanglish:
          'Correct-a kandupidicheenga! Sumaar 243 days, 225 days-ai vida '
          'adhigam. Venus romba slow-a rotate aagudhu.',
    ),
    challengeGentleFeedback: const LocalizedText(
      english:
          'Good try! The spin relative to distant stars takes about 243 days, '
          'which is longer than Venus’s 225-day trip around the Sun.',
      tamil:
          'நல்ல முயற்சி! தொலைவில் உள்ள நட்சத்திரங்களை ஒப்பிட்ட சுழற்சி '
          'சுமார் 243 நாட்கள் ஆகும். இது சூரியனைச் சுற்றும் 225 நாட்களைவிட '
          'அதிகம்.',
      tanglish:
          'Good try! Dhoorathula irukkira stars-ai compare panna rotation '
          'sumaar 243 days aagum. Idhu Sun-ai sutri varum 225 days-ai vida '
          'adhigam.',
    ),
    summaryHeading: const LocalizedText(
      english: 'Our Venus discoveries',
      tamil: 'வெள்ளியைப் பற்றிய நமது கண்டுபிடிப்புகள்',
      tanglish: 'Namma Venus discoveries',
    ),
  );
}
