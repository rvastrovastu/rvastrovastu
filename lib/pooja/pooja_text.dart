import 'package:flutter/widgets.dart';

/// Text for the screens that only the App Store pooja app has (Today,
/// Family, Japa, Welcome). English and Hindi; other languages show English
/// until they are translated.
///
/// Shared screens (Pandit, Vastu, Calendar, Account) use AppLocalizations,
/// with a few lines reworded for this app in pooja_localizations.dart.
class PoojaText {
  const PoojaText();

  static PoojaText of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'hi'
      ? const _PoojaTextHi()
      : const PoojaText();

  // ---- Tabs
  String get tabToday => 'Today';
  String get tabCalendar => 'Calendar';
  String get tabPoojas => 'Poojas';
  String get tabHome => 'Vastu';
  String get tabFamily => 'Family';

  // ---- Welcome
  String get welcomeTitle => "Your family's poojas, made easy";
  String get welcomeBody =>
      'Book a verified pandit near you or online, follow every pooja step by '
      'step together, keep family dates by the Hindu calendar and check your '
      "home's Vastu.";
  String get welcomePoint1 => 'Pandits near you, ID-checked, prices up front';
  String get welcomePoint2 => 'Live vidhi on every phone in the family';
  String get welcomePoint3 => 'Shraddh, tithi birthdays and samskaras';
  String get welcomePoint4 => 'Vastu for your home from a floor plan';
  String get welcomeStart => 'Get started';

  // ---- Today
  String greeting(String? name) =>
      name == null || name.isEmpty ? 'Namaste' : 'Namaste, $name';
  String get account => 'Account';
  String get reminders => 'Reminders';
  String get panchangTitle => "Today's Panchang";
  String get sunrise => 'Sunrise';
  String get rahuKaal => 'Rahu Kaal';
  String get abhijit => 'Abhijit';
  String get panchangMore => 'Full Panchang and timings';
  String get panchangNoPlace =>
      'Allow location to see today\'s Panchang for your city.';
  String get panchangError =>
      "Couldn't work out today's Panchang. Pull down to try again.";
  String get upNext => 'Up next';
  String get followLive => 'Follow live';
  String get bookingDetails => 'Details';
  String get atHome => 'At home';
  String get online => 'Online';
  String get noBookingTitle => 'No pooja booked yet';
  String get noBookingBody =>
      'Find a verified pandit near you or online. Prices are shown before '
      'you book.';
  String get findPandit => 'Find a pandit';
  String get familyComingUp => 'Coming up for your family';
  String get seeAll => 'See all';
  String get familyEmpty =>
      'Add shraddh, birthdays by tithi and samskaras. We work out the date '
      'every year.';
  String get addDate => 'Add a date';
  String get sadhanaTitle => 'Daily sadhana';
  String sadhanaDone(int done, int total) => '$done of $total today';
  String streak(int days) => switch (days) {
    0 => 'Start today',
    1 => '1 day',
    _ => '$days days in a row',
  };
  String get streakNote => 'One missed day a week keeps your streak.';
  String get japaTitle => 'Japa, 108 times';
  String get japaSub => 'With the mala counter';
  String get diyaTitle => 'Light a diya';
  String get diyaSub => 'Morning or evening, in the north-east if you can';
  String get vidhiTitle => 'Read about the next festival';
  String vidhiSub(String festival) => '$festival: what to do and when';
  String get vidhiSubNone => 'Festival guides with samagri and steps';
  String get homeVastu => "Your home's Vastu";
  String vastuScore(int score) => '$score/100';
  String get vastuOpen => 'Open your plan';
  String get vastuEmpty => "Check your home's Vastu from a floor plan";
  String get vastuAdd => 'Add a floor plan';
  String get panditCardTitle => 'Book a pandit';
  String get panditCardBody =>
      'At home or online. ID-checked pandits, prices set by each pandit and '
      'shown before you book.';
  String inDays(int days) => days == 0
      ? 'Today'
      : days == 1
      ? 'Tomorrow'
      : 'In $days days';

  // ---- Today, extra
  String get sadhanaSubtitle => 'About 5 minutes, at your own pace';
  String get japaShort => 'Japa 108';
  String get diyaShort => 'Diya';
  String get vidhiShort => 'Festival';
  String get allDone => 'All done today. Well kept!';
  String get festivals => 'Festivals';
  String get floorPlan => 'Floor plan';
  String get myBookings => 'My bookings';
  String get vastuScoreLabel => 'Vastu score';
  String get familyDatesHint => 'Shraddh, tithi birthdays, samskaras';
  String get kindHelp =>
      'Samskaras: namkaran, annaprashan, mundan, vidyarambh, upanayan…';

  // ---- Today, sky and diya
  String skyGreeting(int hour) => hour >= 4 && hour < 11
      ? 'Shubh prabhat'
      : hour < 16
      ? 'Namaste'
      : hour < 20
      ? 'Shubh sandhya'
      : 'Shubh ratri';
  String get diyaTapToLight => 'Tap the diya to light it';
  String get diyaLit => 'Your diya is lit';
  String get diyaLitSub => 'May your home be filled with light';
  String get daysToGo => 'days to go';
  String get daysToGoOne => 'day to go';
  String get festivalIsToday => 'Today';
  String get nextFestival => 'Next festival';
  String get pujaVidhi => 'Puja vidhi';
  String get nowBadge => 'Now';
  String get overBadge => 'Over';
  String get nakshatra => 'Nakshatra';
  String get sunset => 'Sunset';
  String get familyAddShort => 'Add a date';
  String get exploreTitle => 'Explore';
  String get vastuCardSub => 'Directions, entrance and a score for every room';
  String get retry => 'Try again';
  String get bookShort => 'Book pandit';

  // ---- Family
  String get familyTitle => 'Family';
  String get members => 'Family members';
  String get addMember => 'Add a member';
  String get sankalpNote =>
      'Names and gotra go to your pandit for the sankalp of every pooja.';
  String get noMembers => 'Add the people you do poojas for.';
  String get dates => 'Family dates';
  String get noDates =>
      'Shraddh and birthdays that follow the Hindu calendar move every year. '
      'Add them once and see the date for your city each year.';
  String nextOn(String date) => 'Next: $date';
  String get dateUnknown => 'Next date not found this year';
  String get delete => 'Delete';
  String get edit => 'Edit';
  String get save => 'Save';
  String get cancel => 'Cancel';
  String deleteQuestion(String name) => 'Delete $name?';

  // ---- Member form
  String get memberTitle => 'Family member';
  String get name => 'Name';
  String get nameRequired => 'Enter a name';
  String get relation => 'Relation';
  String relationName(String key) => switch (key) {
    'Self' => 'Me',
    'Spouse' => 'Husband or wife',
    'Child' => 'Son or daughter',
    'Parent' => 'Father or mother',
    'Grandparent' => 'Grandparent',
    'Sibling' => 'Brother or sister',
    _ => 'Other',
  };
  String get gender => 'Gender';
  String get male => 'Male';
  String get female => 'Female';
  String get dateOfBirth => 'Date of birth';
  String get dateOfBirthHelp => 'Used for samskaras such as mundan';
  String get pickDate => 'Pick a date';
  String get gotra => 'Gotra (optional)';
  String get gotraHelp => 'Said in the sankalp of every pooja';

  // ---- Date form
  String get dateTitle => 'Family date';
  String get forWhom => 'For whom';
  String get kind => 'What is it';
  String kindName(String key) => switch (key) {
    'shraddh' => 'Shraddh (remembrance)',
    'birthday' => 'Birthday',
    'anniversary' => 'Anniversary',
    'samskara' => 'Samskara',
    _ => 'Other',
  };
  String get byTithi => 'By Hindu calendar';
  String get byDate => 'By date';
  String get month => 'Month (amanta)';
  String get paksha => 'Paksha';
  String get shukla => 'Shukla (waxing)';
  String get krishna => 'Krishna (waning)';
  String get tithi => 'Tithi';
  String get date => 'Date';
  String get note => 'Note (optional)';
  String get tithiHelp =>
      'Months are amanta (new moon to new moon). The date shown is the day '
      'that tithi is running at sunrise in your city.';

  // ---- Japa
  String get japaPage => 'Japa';
  String get mantra => 'Mantra';
  String get tapToCount => 'Tap anywhere to count';
  String malaDone(int malas) =>
      malas == 1 ? '1 mala done' : '$malas malas done';
  String get reset => 'Reset';
}

class _PoojaTextHi extends PoojaText {
  const _PoojaTextHi();

  @override
  String get tabToday => 'आज';
  @override
  String get tabCalendar => 'पंचांग';
  @override
  String get tabPoojas => 'पूजा';
  @override
  String get tabHome => 'वास्तु';
  @override
  String get tabFamily => 'परिवार';

  @override
  String get welcomeTitle => 'परिवार की पूजा, अब आसान';
  @override
  String get welcomeBody =>
      'अपने पास या ऑनलाइन सत्यापित पंडित बुक करें, हर पूजा को साथ मिलकर '
      'चरण-दर-चरण करें, परिवार की तिथियाँ हिंदू पंचांग से रखें और घर का '
      'वास्तु देखें।';
  @override
  String get welcomePoint1 => 'पास के पंडित, पहचान जाँची हुई, कीमत पहले से';
  @override
  String get welcomePoint2 => 'परिवार के हर फ़ोन पर लाइव विधि';
  @override
  String get welcomePoint3 => 'श्राद्ध, तिथि से जन्मदिन और संस्कार';
  @override
  String get welcomePoint4 => 'नक्शे से घर का वास्तु';
  @override
  String get welcomeStart => 'शुरू करें';

  @override
  String greeting(String? name) =>
      name == null || name.isEmpty ? 'नमस्ते' : 'नमस्ते, $name';
  @override
  String get account => 'खाता';
  @override
  String get reminders => 'रिमाइंडर';
  @override
  String get panchangTitle => 'आज का पंचांग';
  @override
  String get sunrise => 'सूर्योदय';
  @override
  String get rahuKaal => 'राहु काल';
  @override
  String get abhijit => 'अभिजित';
  @override
  String get panchangMore => 'पूरा पंचांग और समय';
  @override
  String get panchangNoPlace =>
      'अपने शहर का पंचांग देखने के लिए लोकेशन की अनुमति दें।';
  @override
  String get panchangError =>
      'आज का पंचांग नहीं निकल पाया। फिर से कोशिश करने के लिए नीचे खींचें।';
  @override
  String get upNext => 'अगली पूजा';
  @override
  String get followLive => 'लाइव देखें';
  @override
  String get bookingDetails => 'विवरण';
  @override
  String get atHome => 'घर पर';
  @override
  String get online => 'ऑनलाइन';
  @override
  String get noBookingTitle => 'अभी कोई पूजा बुक नहीं';
  @override
  String get noBookingBody =>
      'अपने पास या ऑनलाइन सत्यापित पंडित खोजें। बुक करने से पहले कीमत दिखती है।';
  @override
  String get findPandit => 'पंडित खोजें';
  @override
  String get familyComingUp => 'परिवार के आने वाले दिन';
  @override
  String get seeAll => 'सभी देखें';
  @override
  String get familyEmpty =>
      'श्राद्ध, तिथि से जन्मदिन और संस्कार जोड़ें। हर साल की तारीख हम निकालेंगे।';
  @override
  String get addDate => 'तिथि जोड़ें';
  @override
  String get sadhanaTitle => 'दैनिक साधना';
  @override
  String sadhanaDone(int done, int total) => 'आज $total में से $done';
  @override
  String streak(int days) => switch (days) {
    0 => 'आज से शुरू करें',
    1 => '1 दिन',
    _ => 'लगातार $days दिन',
  };
  @override
  String get streakNote => 'हफ़्ते में एक दिन छूटने पर भी सिलसिला बना रहता है।';
  @override
  String get japaTitle => 'जप, 108 बार';
  @override
  String get japaSub => 'माला काउंटर के साथ';
  @override
  String get diyaTitle => 'दीया जलाएँ';
  @override
  String get diyaSub => 'सुबह या शाम, हो सके तो ईशान कोण में';
  @override
  String get vidhiTitle => 'अगले त्योहार के बारे में पढ़ें';
  @override
  String vidhiSub(String festival) => '$festival: क्या करें और कब';
  @override
  String get vidhiSubNone => 'सामग्री और विधि के साथ त्योहार गाइड';
  @override
  String get homeVastu => 'आपके घर का वास्तु';
  @override
  String get vastuOpen => 'अपना नक्शा खोलें';
  @override
  String get vastuEmpty => 'नक्शे से अपने घर का वास्तु देखें';
  @override
  String get vastuAdd => 'नक्शा जोड़ें';
  @override
  String get panditCardTitle => 'पंडित बुक करें';
  @override
  String get panditCardBody =>
      'घर पर या ऑनलाइन। पहचान जाँचे हुए पंडित, हर पंडित की अपनी कीमत, बुक '
      'करने से पहले दिखती है।';
  @override
  String inDays(int days) => days == 0
      ? 'आज'
      : days == 1
      ? 'कल'
      : '$days दिन में';

  @override
  String get sadhanaSubtitle => 'लगभग 5 मिनट, अपनी गति से';
  @override
  String get japaShort => 'जप 108';
  @override
  String get diyaShort => 'दीया';
  @override
  String get vidhiShort => 'त्योहार';
  @override
  String get allDone => 'आज की साधना पूरी। बहुत बढ़िया!';
  @override
  String get festivals => 'त्योहार';
  @override
  String get floorPlan => 'नक्शा';
  @override
  String get myBookings => 'मेरी बुकिंग';
  @override
  String get vastuScoreLabel => 'वास्तु स्कोर';
  @override
  String get familyDatesHint => 'श्राद्ध, तिथि से जन्मदिन, संस्कार';
  @override
  String get kindHelp =>
      'संस्कार: नामकरण, अन्नप्राशन, मुंडन, विद्यारंभ, उपनयन…';

  @override
  String skyGreeting(int hour) => hour >= 4 && hour < 11
      ? 'शुभ प्रभात'
      : hour < 16
      ? 'नमस्ते'
      : hour < 20
      ? 'शुभ संध्या'
      : 'शुभ रात्रि';
  @override
  String get diyaTapToLight => 'दीया जलाने के लिए उसे छुएँ';
  @override
  String get diyaLit => 'आपका दीया जल रहा है';
  @override
  String get diyaLitSub => 'आपका घर प्रकाश से भरा रहे';
  @override
  String get daysToGo => 'दिन बाकी';
  @override
  String get daysToGoOne => 'दिन बाकी';
  @override
  String get festivalIsToday => 'आज';
  @override
  String get nextFestival => 'अगला त्योहार';
  @override
  String get pujaVidhi => 'पूजा विधि';
  @override
  String get nowBadge => 'अभी';
  @override
  String get overBadge => 'बीत गया';
  @override
  String get nakshatra => 'नक्षत्र';
  @override
  String get sunset => 'सूर्यास्त';
  @override
  String get familyAddShort => 'तिथि जोड़ें';
  @override
  String get exploreTitle => 'और देखें';
  @override
  String get vastuCardSub => 'दिशाएँ, मुख्य द्वार और हर कमरे का स्कोर';
  @override
  String get retry => 'फिर कोशिश करें';
  @override
  String get bookShort => 'पंडित बुलाएँ';

  @override
  String get familyTitle => 'परिवार';
  @override
  String get members => 'परिवार के सदस्य';
  @override
  String get addMember => 'सदस्य जोड़ें';
  @override
  String get sankalpNote =>
      'नाम और गोत्र हर पूजा के संकल्प के लिए पंडित जी तक पहुँचते हैं।';
  @override
  String get noMembers => 'जिनके लिए पूजा करते हैं, उन्हें जोड़ें।';
  @override
  String get dates => 'परिवार की तिथियाँ';
  @override
  String get noDates =>
      'हिंदू पंचांग से चलने वाले श्राद्ध और जन्मदिन हर साल बदलते हैं। एक बार '
      'जोड़ें, हर साल अपने शहर की तारीख देखें।';
  @override
  String nextOn(String date) => 'अगली: $date';
  @override
  String get dateUnknown => 'इस साल अगली तारीख नहीं मिली';
  @override
  String get delete => 'हटाएँ';
  @override
  String get edit => 'बदलें';
  @override
  String get save => 'सेव करें';
  @override
  String get cancel => 'रद्द करें';
  @override
  String deleteQuestion(String name) => '$name हटाएँ?';

  @override
  String get memberTitle => 'परिवार का सदस्य';
  @override
  String get name => 'नाम';
  @override
  String get nameRequired => 'नाम लिखें';
  @override
  String get relation => 'रिश्ता';
  @override
  String relationName(String key) => switch (key) {
    'Self' => 'मैं',
    'Spouse' => 'पति या पत्नी',
    'Child' => 'बेटा या बेटी',
    'Parent' => 'पिता या माता',
    'Grandparent' => 'दादा-दादी / नाना-नानी',
    'Sibling' => 'भाई या बहन',
    _ => 'अन्य',
  };
  @override
  String get gender => 'लिंग';
  @override
  String get male => 'पुरुष';
  @override
  String get female => 'महिला';
  @override
  String get dateOfBirth => 'जन्म तिथि';
  @override
  String get dateOfBirthHelp => 'मुंडन जैसे संस्कारों के लिए';
  @override
  String get pickDate => 'तारीख चुनें';
  @override
  String get gotra => 'गोत्र (वैकल्पिक)';
  @override
  String get gotraHelp => 'हर पूजा के संकल्प में बोला जाता है';

  @override
  String get dateTitle => 'परिवार की तिथि';
  @override
  String get forWhom => 'किसके लिए';
  @override
  String get kind => 'क्या है';
  @override
  String kindName(String key) => switch (key) {
    'shraddh' => 'श्राद्ध',
    'birthday' => 'जन्मदिन',
    'anniversary' => 'वर्षगाँठ',
    'samskara' => 'संस्कार',
    _ => 'अन्य',
  };
  @override
  String get byTithi => 'हिंदू पंचांग से';
  @override
  String get byDate => 'तारीख से';
  @override
  String get month => 'मास (अमांत)';
  @override
  String get paksha => 'पक्ष';
  @override
  String get shukla => 'शुक्ल';
  @override
  String get krishna => 'कृष्ण';
  @override
  String get tithi => 'तिथि';
  @override
  String get date => 'तारीख';
  @override
  String get note => 'नोट (वैकल्पिक)';
  @override
  String get tithiHelp =>
      'मास अमांत हैं (अमावस्या से अमावस्या)। दिखाई गई तारीख वह दिन है जब '
      'आपके शहर में सूर्योदय के समय वह तिथि हो।';

  @override
  String get japaPage => 'जप';
  @override
  String get mantra => 'मंत्र';
  @override
  String get tapToCount => 'गिनने के लिए कहीं भी छुएँ';
  @override
  String malaDone(int malas) => '$malas माला पूरी';
  @override
  String get reset => 'फिर से';
}
