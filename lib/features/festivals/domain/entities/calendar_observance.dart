import 'indian_region.dart';

/// Festivals and vrats the calendar can produce.
///
/// The enum name is the localization key used by `festivalName` in the ARB
/// files, so keep the two in sync.
enum ObservanceId {
  makarSankranti,
  vasantPanchami,
  mahaShivaratri,
  holi,
  ugadi,
  ramNavami,
  hanumanJayanti,
  akshayaTritiya,
  nirjalaEkadashi,
  devshayaniEkadashi,
  guruPurnima,
  rakshaBandhan,
  janmashtami,
  ganeshChaturthi,
  navratri,
  dussehra,
  karvaChauth,
  dhanteras,
  diwali,
  devUthaniEkadashi,
  // Recurring monthly vrats.
  ekadashi,
  purnima,
  amavasya,
  pradosh,
  sankashti,
  masikShivaratri,
  // Regional festivals, celebrated in the states listed in
  // [ObservanceIdInfo.regions].
  lohri,
  pongal,
  uttarayan,
  maghBihu,
  thaiPusam,
  luiNgaiNi,
  sekrenyi,
  nyokum,
  phoolDei,
  dolJatra,
  yaoshang,
  gangaur,
  sarhul,
  cheiraoba,
  navreh,
  mopin,
  baisakhi,
  vishu,
  puthandu,
  bohagBihu,
  pohelaBoishakh,
  panaSankranti,
  moatsu,
  buddhaPurnima,
  jamaiSasthi,
  rajaParba,
  rathYatra,
  harela,
  kharchiPuja,
  hareli,
  aadiPerukku,
  hariyaliTeej,
  onam,
  pola,
  solung,
  hartalikaTeej,
  nuakhai,
  karmaPuja,
  jitiya,
  mahalaya,
  bathukamma,
  katiBihu,
  durgaPuja,
  kojagariLakshmiPuja,
  kaliPuja,
  gujaratiNewYear,
  ningolChakouba,
  chhathPuja,
  guruNanakJayanti,
  devDeepawali,
  boitaBandana,
  karthigaiDeepam,
  hornbillFestival,
  vaikunthaEkadashi,
  // Festivals of other faiths; see [ObservanceIdInfo.faith].
  ramadanBegins,
  shabEBarat,
  eidUlFitr,
  eidUlAdha,
  islamicNewYear,
  ashura,
  miladUnNabi,
  ashWednesday,
  palmSunday,
  goodFriday,
  easter,
  christmas,
  guruGobindSinghJayanti,
  holaMohalla,
  guruArjanDevMartyrdom,
  guruTeghBahadurMartyrdom,
  mahavirJayanti,
  paryushanBegins,
  samvatsari,
  jamshediNavroz,
  parsiNewYear,
  khordadSal,
}

enum ObservanceCategory {
  festival,
  ekadashi,
  fullNewMoon,
  vrat,
  regional,
  otherFaiths,
}

/// Faiths other than Hinduism whose festivals the calendar shows. The enum
/// name is the localization key used by `festivalFaith`.
enum Faith { islam, christianity, sikhism, jainism, buddhism, zoroastrianism }

const Map<ObservanceId, Faith> faithFestivals = {
  ObservanceId.ramadanBegins: Faith.islam,
  ObservanceId.shabEBarat: Faith.islam,
  ObservanceId.eidUlFitr: Faith.islam,
  ObservanceId.eidUlAdha: Faith.islam,
  ObservanceId.islamicNewYear: Faith.islam,
  ObservanceId.ashura: Faith.islam,
  ObservanceId.miladUnNabi: Faith.islam,
  ObservanceId.ashWednesday: Faith.christianity,
  ObservanceId.palmSunday: Faith.christianity,
  ObservanceId.goodFriday: Faith.christianity,
  ObservanceId.easter: Faith.christianity,
  ObservanceId.christmas: Faith.christianity,
  ObservanceId.guruNanakJayanti: Faith.sikhism,
  ObservanceId.guruGobindSinghJayanti: Faith.sikhism,
  ObservanceId.holaMohalla: Faith.sikhism,
  ObservanceId.guruArjanDevMartyrdom: Faith.sikhism,
  ObservanceId.guruTeghBahadurMartyrdom: Faith.sikhism,
  ObservanceId.mahavirJayanti: Faith.jainism,
  ObservanceId.paryushanBegins: Faith.jainism,
  ObservanceId.samvatsari: Faith.jainism,
  ObservanceId.buddhaPurnima: Faith.buddhism,
  ObservanceId.jamshediNavroz: Faith.zoroastrianism,
  ObservanceId.parsiNewYear: Faith.zoroastrianism,
  ObservanceId.khordadSal: Faith.zoroastrianism,
};

const _north = {
  IndianRegion.punjab,
  IndianRegion.haryana,
  IndianRegion.himachalPradesh,
  IndianRegion.chandigarh,
  IndianRegion.delhi,
  IndianRegion.jammuKashmir,
};
const _bengalAndEast = {
  IndianRegion.westBengal,
  IndianRegion.odisha,
  IndianRegion.assam,
  IndianRegion.tripura,
};
const _tamil = {IndianRegion.tamilNadu, IndianRegion.puducherry};

/// Where each regional festival is celebrated. Festivals not listed here
/// are observed across India.
const Map<ObservanceId, Set<IndianRegion>> regionalFestivalRegions = {
  ObservanceId.lohri: _north,
  ObservanceId.pongal: _tamil,
  ObservanceId.uttarayan: {
    IndianRegion.gujarat,
    IndianRegion.dadraNagarHaveliDamanDiu,
  },
  ObservanceId.maghBihu: {IndianRegion.assam},
  ObservanceId.thaiPusam: {..._tamil, IndianRegion.kerala},
  ObservanceId.luiNgaiNi: {IndianRegion.manipur, IndianRegion.nagaland},
  ObservanceId.sekrenyi: {IndianRegion.nagaland},
  ObservanceId.nyokum: {IndianRegion.arunachalPradesh},
  ObservanceId.phoolDei: {IndianRegion.uttarakhand},
  ObservanceId.dolJatra: _bengalAndEast,
  ObservanceId.yaoshang: {IndianRegion.manipur},
  ObservanceId.gangaur: {
    IndianRegion.rajasthan,
    IndianRegion.madhyaPradesh,
    IndianRegion.gujarat,
  },
  ObservanceId.sarhul: {IndianRegion.jharkhand},
  ObservanceId.cheiraoba: {IndianRegion.manipur},
  ObservanceId.navreh: {IndianRegion.jammuKashmir},
  ObservanceId.mopin: {IndianRegion.arunachalPradesh},
  ObservanceId.baisakhi: _north,
  ObservanceId.vishu: {IndianRegion.kerala},
  ObservanceId.puthandu: _tamil,
  ObservanceId.bohagBihu: {IndianRegion.assam},
  ObservanceId.pohelaBoishakh: {IndianRegion.westBengal, IndianRegion.tripura},
  ObservanceId.panaSankranti: {IndianRegion.odisha},
  ObservanceId.moatsu: {IndianRegion.nagaland},
  ObservanceId.jamaiSasthi: {IndianRegion.westBengal, IndianRegion.tripura},
  ObservanceId.rajaParba: {IndianRegion.odisha},
  ObservanceId.rathYatra: {IndianRegion.odisha, IndianRegion.westBengal},
  ObservanceId.harela: {IndianRegion.uttarakhand},
  ObservanceId.kharchiPuja: {IndianRegion.tripura},
  ObservanceId.hareli: {IndianRegion.chhattisgarh},
  ObservanceId.aadiPerukku: _tamil,
  ObservanceId.hariyaliTeej: {
    IndianRegion.rajasthan,
    IndianRegion.haryana,
    IndianRegion.uttarPradesh,
    IndianRegion.punjab,
    IndianRegion.madhyaPradesh,
    IndianRegion.delhi,
  },
  ObservanceId.onam: {IndianRegion.kerala},
  ObservanceId.pola: {IndianRegion.maharashtra, IndianRegion.chhattisgarh},
  ObservanceId.solung: {IndianRegion.arunachalPradesh},
  ObservanceId.hartalikaTeej: {
    IndianRegion.uttarPradesh,
    IndianRegion.bihar,
    IndianRegion.jharkhand,
    IndianRegion.rajasthan,
    IndianRegion.madhyaPradesh,
    IndianRegion.maharashtra,
    IndianRegion.chhattisgarh,
  },
  ObservanceId.nuakhai: {IndianRegion.odisha, IndianRegion.chhattisgarh},
  ObservanceId.karmaPuja: {
    IndianRegion.jharkhand,
    IndianRegion.chhattisgarh,
    IndianRegion.odisha,
  },
  ObservanceId.jitiya: {
    IndianRegion.bihar,
    IndianRegion.jharkhand,
    IndianRegion.uttarPradesh,
  },
  ObservanceId.mahalaya: _bengalAndEast,
  ObservanceId.bathukamma: {IndianRegion.telangana},
  ObservanceId.katiBihu: {IndianRegion.assam},
  ObservanceId.durgaPuja: {
    ..._bengalAndEast,
    IndianRegion.bihar,
    IndianRegion.jharkhand,
  },
  ObservanceId.kojagariLakshmiPuja: _bengalAndEast,
  ObservanceId.kaliPuja: _bengalAndEast,
  ObservanceId.gujaratiNewYear: {
    IndianRegion.gujarat,
    IndianRegion.dadraNagarHaveliDamanDiu,
  },
  ObservanceId.ningolChakouba: {IndianRegion.manipur},
  ObservanceId.chhathPuja: {
    IndianRegion.bihar,
    IndianRegion.jharkhand,
    IndianRegion.uttarPradesh,
    IndianRegion.delhi,
  },
  ObservanceId.devDeepawali: {IndianRegion.uttarPradesh},
  ObservanceId.boitaBandana: {IndianRegion.odisha},
  ObservanceId.karthigaiDeepam: _tamil,
  ObservanceId.hornbillFestival: {IndianRegion.nagaland},
  ObservanceId.vaikunthaEkadashi: {
    ..._tamil,
    IndianRegion.andhraPradesh,
    IndianRegion.telangana,
    IndianRegion.karnataka,
    IndianRegion.kerala,
  },
};

extension ObservanceIdInfo on ObservanceId {
  /// States where this festival is celebrated; empty for all-India ones.
  Set<IndianRegion> get regions => regionalFestivalRegions[this] ?? const {};

  bool get isRegional => regionalFestivalRegions.containsKey(this);

  /// The faith this festival belongs to, or `null` for Hindu observances.
  Faith? get faith => faithFestivals[this];

  /// Festivals with a short about page rather than a puja guide.
  bool get hasPujaGuide => !isRegional && faith == null;

  /// Whether this shows for someone in [region]. With no region chosen,
  /// every festival shows.
  bool shownIn(IndianRegion? region) =>
      !isRegional || region == null || regions.contains(region);

  ObservanceCategory get category {
    if (isRegional) return ObservanceCategory.regional;
    if (faith != null) return ObservanceCategory.otherFaiths;
    switch (this) {
      case ObservanceId.ekadashi:
      case ObservanceId.nirjalaEkadashi:
      case ObservanceId.devshayaniEkadashi:
      case ObservanceId.devUthaniEkadashi:
        return ObservanceCategory.ekadashi;
      case ObservanceId.purnima:
      case ObservanceId.amavasya:
        return ObservanceCategory.fullNewMoon;
      case ObservanceId.pradosh:
      case ObservanceId.sankashti:
      case ObservanceId.masikShivaratri:
        return ObservanceCategory.vrat;
      default:
        return ObservanceCategory.festival;
    }
  }

  bool get isMajorFestival =>
      category == ObservanceCategory.festival ||
      category == ObservanceCategory.regional ||
      this == ObservanceId.nirjalaEkadashi ||
      this == ObservanceId.devshayaniEkadashi ||
      this == ObservanceId.devUthaniEkadashi;
}

class CalendarObservance {
  /// Local calendar date (date-only).
  final DateTime date;
  final ObservanceId id;

  /// 0–29 tithi the observance follows, or `null` for solar events.
  final int? tithiIndex;

  const CalendarObservance({
    required this.date,
    required this.id,
    this.tithiIndex,
  });

  /// Shukla (bright) half for tithis 0–14.
  bool? get isShukla => tithiIndex == null ? null : tithiIndex! < 15;

  @override
  bool operator ==(Object other) =>
      other is CalendarObservance && other.date == date && other.id == id;

  @override
  int get hashCode => Object.hash(date, id);

  @override
  String toString() =>
      'CalendarObservance(${date.toIso8601String().substring(0, 10)}, '
      '${id.name})';
}
