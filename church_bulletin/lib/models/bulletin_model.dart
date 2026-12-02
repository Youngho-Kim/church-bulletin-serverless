import 'package:cloud_firestore/cloud_firestore.dart';

class Bulletin {
  final String id;
  final String date;
  final String volume;
  final String motto;
  final String mottoVerse;

  // 주일 오전 예배
  final String presider;
  final String callToWorship;
  final String sundayPrayer;
  final String nextWeekPrayer;
  final String sundayHymn1;
  final String sundayHymn1Lyrics;
  final String sundayScripture;
  final String sundayScriptureText;
  final String sermonSeries;
  final String sermonTitle;
  final String preacher;
  final String offeringHymn;
  final String offeringHymnLyrics;

  // 수요 예배
  final String wedHymn1;
  final String wedHymn1Lyrics;
  final String wedScripture;
  final String wedScriptureText;
  final String wedTitle;
  final String wedHymn2;
  final String wedHymn2Lyrics;

  // 금요 기도회 & 화·목 저녁기도회
  final String fridayHymn;
  final String fridayPrayer;
  final String fridayScripture;
  final String fridayTitle;
  final String eveningPrayerNote;

  // 다음 주 봉사 안내표
  final String nextWeekWedPrayer;
  final String nextWeekFriPrayer;
  final String nextWeekUshers;
  final String nextWeekOfferingCommittee;
  final String nextWeekKitchenService;
  final String nextWeekGeneralService;

  // 성도들의 우체통 (소식 & 선교편지 & 미디어)
  final List<String> announcements;
  final String missionTitle;
  final String missionContent;
  final List<String> imageUrls;
  final String youtubeUrl;

  Bulletin({
    required this.id,
    required this.date,
    required this.volume,
    this.motto = '그리스도를 닮아가는 공동체',
    this.mottoVerse = '범사에 그에게까지 자랄지라 그는 머리니 곧 그리스도라 (엡 4:15)',
    required this.presider,
    this.callToWorship = '요 4:24',
    required this.sundayPrayer,
    required this.nextWeekPrayer,
    required this.sundayHymn1,
    this.sundayHymn1Lyrics = '',
    required this.sundayScripture,
    this.sundayScriptureText = '',
    required this.sermonSeries,
    required this.sermonTitle,
    required this.preacher,
    required this.offeringHymn,
    this.offeringHymnLyrics = '',
    this.wedHymn1 = '',
    this.wedHymn1Lyrics = '',
    this.wedScripture = '',
    this.wedScriptureText = '',
    this.wedTitle = '',
    this.wedHymn2 = '',
    this.wedHymn2Lyrics = '',
    this.fridayHymn = '',
    this.fridayPrayer = '다 함께',
    this.fridayScripture = '',
    this.fridayTitle = '',
    this.eveningPrayerNote = '저녁기도회(화,목) · 저녁 7시 30분',
    this.nextWeekWedPrayer = '합심 기도',
    this.nextWeekFriPrayer = '합심 기도',
    this.nextWeekUshers = '',
    this.nextWeekOfferingCommittee = '',
    this.nextWeekKitchenService = '식당 봉사부',
    this.nextWeekGeneralService = '각 구역 및 부서',
    this.announcements = const [],
    this.missionTitle = '',
    this.missionContent = '',
    this.imageUrls = const [],
    this.youtubeUrl = '',
  });

  factory Bulletin.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final preacherVal = (data['preacher'] ?? '박건용 목사').toString();
    final presiderVal = (data['presider'] ?? '').toString().trim();
    final legacyWedFri = (data['nextWeekWedFriPrayer'] ?? '합심 기도').toString();

    return Bulletin(
      id: doc.id,
      date: (data['date'] ?? doc.id).toString(),
      volume: (data['volume'] ?? '').toString(),
      motto: (data['motto'] ?? '그리스도를 닮아가는 공동체').toString(),
      mottoVerse: (data['mottoVerse'] ?? '범사에 그에게까지 자랄지라 그는 머리니 곧 그리스도라 (엡 4:15)').toString(),
      presider: presiderVal.isNotEmpty ? presiderVal : preacherVal,
      callToWorship: (data['callToWorship'] ?? '요 4:24').toString(),
      sundayPrayer: (data['sundayPrayer'] ?? '').toString(),
      nextWeekPrayer: (data['nextWeekPrayer'] ?? '').toString(),
      sundayHymn1: (data['sundayHymn1'] ?? '').toString(),
      sundayHymn1Lyrics: (data['sundayHymn1Lyrics'] ?? '').toString(),
      sundayScripture: (data['sundayScripture'] ?? '').toString(),
      sundayScriptureText: (data['sundayScriptureText'] ?? '').toString(),
      sermonSeries: (data['sermonSeries'] ?? '').toString(),
      sermonTitle: (data['sermonTitle'] ?? '').toString(),
      preacher: preacherVal,
      offeringHymn: (data['offeringHymn'] ?? '').toString(),
      offeringHymnLyrics: (data['offeringHymnLyrics'] ?? '').toString(),
      wedHymn1: (data['wedHymn1'] ?? '').toString(),
      wedHymn1Lyrics: (data['wedHymn1Lyrics'] ?? '').toString(),
      wedScripture: (data['wedScripture'] ?? '').toString(),
      wedScriptureText: (data['wedScriptureText'] ?? '').toString(),
      wedTitle: (data['wedTitle'] ?? '').toString(),
      wedHymn2: (data['wedHymn2'] ?? '').toString(),
      wedHymn2Lyrics: (data['wedHymn2Lyrics'] ?? '').toString(),
      fridayHymn: (data['fridayHymn'] ?? '').toString(),
      fridayPrayer: (data['fridayPrayer'] ?? '다 함께').toString(),
      fridayScripture: (data['fridayScripture'] ?? '').toString(),
      fridayTitle: (data['fridayTitle'] ?? '').toString(),
      eveningPrayerNote: (data['eveningPrayerNote'] ?? '저녁기도회(화,목) · 저녁 7시 30분').toString(),
      nextWeekWedPrayer: (data['nextWeekWedPrayer'] ?? legacyWedFri).toString(),
      nextWeekFriPrayer: (data['nextWeekFriPrayer'] ?? legacyWedFri).toString(),
      nextWeekUshers: (data['nextWeekUshers'] ?? '').toString(),
      nextWeekOfferingCommittee: (data['nextWeekOfferingCommittee'] ?? '').toString(),
      nextWeekKitchenService: (data['nextWeekKitchenService'] ?? '식당 봉사부').toString(),
      nextWeekGeneralService: (data['nextWeekGeneralService'] ?? '각 구역 및 부서').toString(),
      announcements: List<String>.from(data['announcements'] ?? []),
      missionTitle: (data['missionTitle'] ?? '').toString(),
      missionContent: (data['missionContent'] ?? '').toString(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      youtubeUrl: (data['youtubeUrl'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'volume': volume,
      'motto': motto,
      'mottoVerse': mottoVerse,
      'presider': presider,
      'callToWorship': callToWorship,
      'sundayPrayer': sundayPrayer,
      'nextWeekPrayer': nextWeekPrayer,
      'sundayHymn1': sundayHymn1,
      'sundayHymn1Lyrics': sundayHymn1Lyrics,
      'sundayScripture': sundayScripture,
      'sundayScriptureText': sundayScriptureText,
      'sermonSeries': sermonSeries,
      'sermonTitle': sermonTitle,
      'preacher': preacher,
      'offeringHymn': offeringHymn,
      'offeringHymnLyrics': offeringHymnLyrics,
      'wedHymn1': wedHymn1,
      'wedHymn1Lyrics': wedHymn1Lyrics,
      'wedScripture': wedScripture,
      'wedScriptureText': wedScriptureText,
      'wedTitle': wedTitle,
      'wedHymn2': wedHymn2,
      'wedHymn2Lyrics': wedHymn2Lyrics,
      'fridayHymn': fridayHymn,
      'fridayPrayer': fridayPrayer,
      'fridayScripture': fridayScripture,
      'fridayTitle': fridayTitle,
      'eveningPrayerNote': eveningPrayerNote,
      'nextWeekWedPrayer': nextWeekWedPrayer,
      'nextWeekFriPrayer': nextWeekFriPrayer,
      'nextWeekUshers': nextWeekUshers,
      'nextWeekOfferingCommittee': nextWeekOfferingCommittee,
      'nextWeekKitchenService': nextWeekKitchenService,
      'nextWeekGeneralService': nextWeekGeneralService,
      'announcements': announcements,
      'missionTitle': missionTitle,
      'missionContent': missionContent,
      'imageUrls': imageUrls,
      'youtubeUrl': youtubeUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class ChurchInfo {
  final String churchIntro;
  final String registrationGuide;
  final String ministers;
  final String officers;
  final String missionaries;
  final String supportedOrgs;
  final String sundaySchedule;
  final String weekdaySchedule;
  final String offeringAccount;
  final String address;
  final String phoneAndWeb;

  ChurchInfo({
    required this.churchIntro,
    required this.registrationGuide,
    required this.ministers,
    required this.officers,
    required this.missionaries,
    required this.supportedOrgs,
    required this.sundaySchedule,
    required this.weekdaySchedule,
    required this.offeringAccount,
    required this.address,
    required this.phoneAndWeb,
  });

  factory ChurchInfo.defaults() {
    return ChurchInfo(
      churchIntro:
          '대방중앙교회는 대한예수교장로회(합동) 교단, 서울노회, 남부시찰회에 소속되어 있는 장로교회입니다.\n'
          '평범한 일상을 살아가며 말씀과 기도로 삶을 세워가고, 이웃을 향한 사랑을 실천하기를 힘쓰는 성도들의 공동체입니다.',
      registrationGuide:
          '1) 교역자에게 의사를 표해 주시거나 예배실·복도에 비치된 등록카드를 작성해 헌금함에 넣어주시면 연락드립니다.\n'
          '2) 등록카드 작성 및 교역자 면담 후 새신자반을 함께 수료하시면 등록교인이 됩니다.',
      ministers: '담임목사: 박건용  |  부목사: 노희성  |  전도사: 윤신',
      officers: '장로: 임익빈  |  안수집사: 이원태',
      missionaries:
          '박순영(미얀마), 양해지/박주이(북아프리카), 김찬종/주연희(태국), 김성환/오선영(부르키나파소), 박성호/차양실(루마니아)',
      supportedOrgs: '다.세.연(다음세대 사역), B.I.M(청소년 사역), KOSTA(국제복음주의학생 연합회)',
      sundaySchedule:
          '1부 예배 : 오전 11:00 (본당)\n'
          '2부 예배 : 오후 2:00 (본당)\n'
          '유치부 / 유초등부 예배 : 오전 11:00 (교육관)\n'
          '청소년 / 청년 예배 : 오후 2:00 (본당)\n'
          '* 영유아들은 본당 내 영유아예배실에서 부모님과 함께 예배드립니다.',
      weekdaySchedule:
          '수요 예배 : 오후 7:30 (본당)\n'
          '저녁 기도회(화, 목) : 오후 7:30 (본당)\n'
          '금요 기도회 : 오후 8:30 (본당)',
      offeringAccount: '우리은행 1005-302-669490 (예금주: 대방중앙교회)',
      address: '서울특별시 동작구 대방동 508번지 대방1차 e편한세상A 상가동 3, 4층 (대방역 2·3번 출구 인근)',
      phoneAndWeb: '교회 전화: 02) 814-5323  |  홈페이지: www.daebangdong.net',
    );
  }

  factory ChurchInfo.fromMap(Map<String, dynamic>? data) {
    final def = ChurchInfo.defaults();
    if (data == null || data.isEmpty) return def;

    String pick(String key, String fallback) {
      final v = (data[key] ?? '').toString().trim();
      return v.isNotEmpty ? v : fallback;
    }

    return ChurchInfo(
      churchIntro: pick('churchIntro', def.churchIntro),
      registrationGuide: pick('registrationGuide', def.registrationGuide),
      ministers: pick('ministers', def.ministers),
      officers: pick('officers', def.officers),
      missionaries: pick('missionaries', def.missionaries),
      supportedOrgs: pick('supportedOrgs', def.supportedOrgs),
      sundaySchedule: pick('sundaySchedule', def.sundaySchedule),
      weekdaySchedule: pick('weekdaySchedule', def.weekdaySchedule),
      offeringAccount: pick('offeringAccount', def.offeringAccount),
      address: pick('address', def.address),
      phoneAndWeb: pick('phoneAndWeb', def.phoneAndWeb),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'churchIntro': churchIntro,
      'registrationGuide': registrationGuide,
      'ministers': ministers,
      'officers': officers,
      'missionaries': missionaries,
      'supportedOrgs': supportedOrgs,
      'sundaySchedule': sundaySchedule,
      'weekdaySchedule': weekdaySchedule,
      'offeringAccount': offeringAccount,
      'address': address,
      'phoneAndWeb': phoneAndWeb,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}