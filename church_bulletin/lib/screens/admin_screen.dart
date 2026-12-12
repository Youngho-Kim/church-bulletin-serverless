import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../models/bulletin_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  static const Color kNavy = Color(0xFF263B7A);

  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  late TabController _tabController;

  // 주간 주보 컨트롤러
  final _dateCtrl = TextEditingController();
  final _volumeCtrl = TextEditingController();
  final _mottoCtrl = TextEditingController(text: '그리스도를 닮아가는 공동체');
  final _mottoVerseCtrl = TextEditingController(
    text: '범사에 그에게까지 자랄지라 그는 머리니 곧 그리스도라 (엡 4:15)',
  );

  final _presiderCtrl = TextEditingController(text: '박건용 목사');
  final _callToWorshipCtrl = TextEditingController(text: '요 4:24');
  final _sundayPrayerCtrl = TextEditingController();
  final _nextWeekPrayerCtrl = TextEditingController();
  final _sundayHymn1Ctrl = TextEditingController();
  final _sundayHymn1LyricsCtrl = TextEditingController();
  final _sundayScriptureCtrl = TextEditingController();
  final _sundayScriptureTextCtrl = TextEditingController();
  final _sermonSeriesCtrl = TextEditingController();
  final _sermonTitleCtrl = TextEditingController();
  final _preacherCtrl = TextEditingController(text: '박건용 목사');
  final _offeringHymnCtrl = TextEditingController();
  final _offeringHymnLyricsCtrl = TextEditingController();

  // 수요예배
  final _wedHymn1Ctrl = TextEditingController();
  final _wedHymn1LyricsCtrl = TextEditingController();
  final _wedScriptureCtrl = TextEditingController();
  final _wedScriptureTextCtrl = TextEditingController();
  final _wedTitleCtrl = TextEditingController();
  final _wedHymn2Ctrl = TextEditingController();
  final _wedHymn2LyricsCtrl = TextEditingController();

  // 금요기도회 & 저녁기도회
  final _fridayHymnCtrl = TextEditingController();
  final _fridayPrayerCtrl = TextEditingController(text: '다 함께');
  final _fridayScriptureCtrl = TextEditingController();
  final _fridayTitleCtrl = TextEditingController();
  final _eveningPrayerNoteCtrl = TextEditingController(
    text: '저녁기도회(화,목) · 저녁 7시 30분',
  );

  // 다음 주 봉사 안내표
  final _nextWeekWedPrayerCtrl = TextEditingController(text: '합심 기도');
  final _nextWeekFriPrayerCtrl = TextEditingController(text: '합심 기도');
  final _nextWeekUshersCtrl = TextEditingController();
  final _nextWeekOfferingCommitteeCtrl = TextEditingController();
  final _nextWeekKitchenServiceCtrl = TextEditingController(text: '식당 봉사부');
  final _nextWeekGeneralServiceCtrl = TextEditingController(text: '각 구역 및 부서');

  // 소식 & 선교편지 & 미디어
  final _announcementsCtrl = TextEditingController();
  final _missionTitleCtrl = TextEditingController();
  final _missionContentCtrl = TextEditingController();
  final _youtubeUrlCtrl = TextEditingController();

  List<String> _uploadedImageUrls = [];
  bool _isUploading = false;
  bool _isSaving = false;

  // 교회 기본 안내 (ChurchSettings/info) 컨트롤러
  final _churchIntroCtrl = TextEditingController();
  final _registrationGuideCtrl = TextEditingController();
  final _ministersCtrl = TextEditingController();
  final _officersCtrl = TextEditingController();
  final _missionariesCtrl = TextEditingController();
  final _supportedOrgsCtrl = TextEditingController();
  final _sundayScheduleCtrl = TextEditingController();
  final _weekdayScheduleCtrl = TextEditingController();
  final _offeringAccountCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneAndWebCtrl = TextEditingController();
  bool _isSavingChurchInfo = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadChurchInfo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [
      _emailCtrl,
      _pwCtrl,
      _dateCtrl,
      _volumeCtrl,
      _mottoCtrl,
      _mottoVerseCtrl,
      _presiderCtrl,
      _callToWorshipCtrl,
      _sundayPrayerCtrl,
      _nextWeekPrayerCtrl,
      _sundayHymn1Ctrl,
      _sundayHymn1LyricsCtrl,
      _sundayScriptureCtrl,
      _sundayScriptureTextCtrl,
      _sermonSeriesCtrl,
      _sermonTitleCtrl,
      _preacherCtrl,
      _offeringHymnCtrl,
      _offeringHymnLyricsCtrl,
      _wedHymn1Ctrl,
      _wedHymn1LyricsCtrl,
      _wedScriptureCtrl,
      _wedScriptureTextCtrl,
      _wedTitleCtrl,
      _wedHymn2Ctrl,
      _wedHymn2LyricsCtrl,
      _fridayHymnCtrl,
      _fridayPrayerCtrl,
      _fridayScriptureCtrl,
      _fridayTitleCtrl,
      _eveningPrayerNoteCtrl,
      _nextWeekWedPrayerCtrl,
      _nextWeekFriPrayerCtrl,
      _nextWeekUshersCtrl,
      _nextWeekOfferingCommitteeCtrl,
      _nextWeekKitchenServiceCtrl,
      _nextWeekGeneralServiceCtrl,
      _announcementsCtrl,
      _missionTitleCtrl,
      _missionContentCtrl,
      _youtubeUrlCtrl,
      _churchIntroCtrl,
      _registrationGuideCtrl,
      _ministersCtrl,
      _officersCtrl,
      _missionariesCtrl,
      _supportedOrgsCtrl,
      _sundayScheduleCtrl,
      _weekdayScheduleCtrl,
      _offeringAccountCtrl,
      _addressCtrl,
      _phoneAndWebCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadChurchInfo() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('ChurchSettings')
          .doc('info')
          .get();
      final info = ChurchInfo.fromMap(doc.data());
      if (!mounted) return;
      setState(() {
        _churchIntroCtrl.text = info.churchIntro;
        _registrationGuideCtrl.text = info.registrationGuide;
        _ministersCtrl.text = info.ministers;
        _officersCtrl.text = info.officers;
        _missionariesCtrl.text = info.missionaries;
        _supportedOrgsCtrl.text = info.supportedOrgs;
        _sundayScheduleCtrl.text = info.sundaySchedule;
        _weekdayScheduleCtrl.text = info.weekdaySchedule;
        _offeringAccountCtrl.text = info.offeringAccount;
        _addressCtrl.text = info.address;
        _phoneAndWebCtrl.text = info.phoneAndWeb;
      });
    } catch (_) {}
  }

  Future<void> _saveChurchInfo() async {
    setState(() => _isSavingChurchInfo = true);
    try {
      final info = ChurchInfo(
        churchIntro: _churchIntroCtrl.text.trim(),
        registrationGuide: _registrationGuideCtrl.text.trim(),
        ministers: _ministersCtrl.text.trim(),
        officers: _officersCtrl.text.trim(),
        missionaries: _missionariesCtrl.text.trim(),
        supportedOrgs: _supportedOrgsCtrl.text.trim(),
        sundaySchedule: _sundayScheduleCtrl.text.trim(),
        weekdaySchedule: _weekdayScheduleCtrl.text.trim(),
        offeringAccount: _offeringAccountCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        phoneAndWeb: _phoneAndWebCtrl.text.trim(),
      );
      await FirebaseFirestore.instance
          .collection('ChurchSettings')
          .doc('info')
          .set(info.toMap(), SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('교회 기본 안내 정보가 저장되어 즉시 반영되었습니다.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('교회 안내 저장 오류: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSavingChurchInfo = false);
    }
  }

  Future<void> _login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _pwCtrl.text.trim(),
      );
      await _loadChurchInfo();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('로그인 실패: $e')),
      );
    }
  }

  void _fillSampleData() {
    setState(() {
      _dateCtrl.text = '2026-12-06';
      _volumeCtrl.text = '제45권 49호';
      _mottoCtrl.text = '그리스도를 닮아가는 공동체';
      _mottoVerseCtrl.text = '범사에 그에게까지 자랄지라 그는 머리니 곧 그리스도라 (엡 4:15)';
      _presiderCtrl.text = '박건용 목사';
      _callToWorshipCtrl.text = '요 4:24';
      _sundayPrayerCtrl.text = '임익빈 장로';
      _nextWeekPrayerCtrl.text = '이원태 안수집사';
      _sundayHymn1Ctrl.text = '122장';
      _sundayHymn1LyricsCtrl.text =
          '(1) 참 반가운 성도여 다 이리 와서 베들레헴 성 안에 가 봅시다\n'
          '저 구유에 누이신 아기를 보고\n'
          '[후렴] 엎드려 절하세 엎드려 절하세 엎드려 절하세 구주 나셨네';
      _sundayScriptureCtrl.text = '눅 2:1~14(신약 89p)';
      _sundayScriptureTextCtrl.text =
          '1 그 때에 가이사 아구스도가 영을 내려 천하로 다 호적하라 하였으니\n'
          '14 지극히 높은 곳에서는 하나님께 영광이요 땅에서는 하나님이 기뻐하신 사람들 중에 평화로다 하니라';
      _sermonSeriesCtrl.text = '누가복음(06)/대림절(01)';
      _sermonTitleCtrl.text = '구주가 나셨으니';
      _preacherCtrl.text = '박건용 목사';
      _offeringHymnCtrl.text = '125장';
      _offeringHymnLyricsCtrl.text = '(1) 천사들의 노래가 하늘에서 들리니 산과 들이 기뻐서 메아리쳐 울린다';
      _wedHymn1Ctrl.text = '382장';
      _wedHymn1LyricsCtrl.text = '';
      _wedScriptureCtrl.text = '스 8:21-23';
      _wedTitleCtrl.text = '하나님께 간구하였더니';
      _wedHymn2Ctrl.text = '391장';
      _wedHymn2LyricsCtrl.text = '';
      _fridayHymnCtrl.text = '364장';
      _fridayPrayerCtrl.text = '다 함께';
      _fridayScriptureCtrl.text = '고린도후서';
      _fridayTitleCtrl.text = '은혜의 보좌 앞으로';
      _eveningPrayerNoteCtrl.text = '저녁기도회(화,목) : 고린도후서 (저녁 7시 30분)';
      _nextWeekWedPrayerCtrl.text = '합심 기도';
      _nextWeekFriPrayerCtrl.text = '합심 기도';
      _nextWeekUshersCtrl.text = '이지영 집사';
      _nextWeekOfferingCommitteeCtrl.text = '함미경 권사, 이원태 안수집사';
      _nextWeekKitchenServiceCtrl.text = '식당 봉사부';
      _nextWeekGeneralServiceCtrl.text = '각 구역 및 부서';
      _announcementsCtrl.text =
          '환영 : 오늘 예배에 참석하신 분들을 주님의 이름으로 환영합니다.\n'
          '행사 : 은혜 가운데 바자회가 마무리 되었습니다.\n'
          '*현금으로 물건 구매하신 분들 중에서 연말정산이 필요하신 분들은 재정부에 말씀해 주세요.\n'
          '모임 : 예배 후에 사역지원부 모임이 있습니다.';
      _missionTitleCtrl.text = '협력 선교사 소식';
      _missionContentCtrl.text = '선교지 사역과 현지 교회의 부흥을 위해 함께 기도해 주세요.';
    });
  }

  void _bindBulletinToForm(Bulletin b) {
    setState(() {
      _dateCtrl.text = b.date;
      _volumeCtrl.text = b.volume;
      _mottoCtrl.text = b.motto;
      _mottoVerseCtrl.text = b.mottoVerse;
      _presiderCtrl.text = b.presider;
      _callToWorshipCtrl.text = b.callToWorship;
      _sundayPrayerCtrl.text = b.sundayPrayer;
      _nextWeekPrayerCtrl.text = b.nextWeekPrayer;
      _sundayHymn1Ctrl.text = b.sundayHymn1;
      _sundayHymn1LyricsCtrl.text = b.sundayHymn1Lyrics;
      _sundayScriptureCtrl.text = b.sundayScripture;
      _sundayScriptureTextCtrl.text = b.sundayScriptureText;
      _sermonSeriesCtrl.text = b.sermonSeries;
      _sermonTitleCtrl.text = b.sermonTitle;
      _preacherCtrl.text = b.preacher;
      _offeringHymnCtrl.text = b.offeringHymn;
      _offeringHymnLyricsCtrl.text = b.offeringHymnLyrics;
      _wedHymn1Ctrl.text = b.wedHymn1;
      _wedHymn1LyricsCtrl.text = b.wedHymn1Lyrics;
      _wedScriptureCtrl.text = b.wedScripture;
      _wedScriptureTextCtrl.text = b.wedScriptureText;
      _wedTitleCtrl.text = b.wedTitle;
      _wedHymn2Ctrl.text = b.wedHymn2;
      _wedHymn2LyricsCtrl.text = b.wedHymn2Lyrics;
      _fridayHymnCtrl.text = b.fridayHymn;
      _fridayPrayerCtrl.text = b.fridayPrayer;
      _fridayScriptureCtrl.text = b.fridayScripture;
      _fridayTitleCtrl.text = b.fridayTitle;
      _eveningPrayerNoteCtrl.text = b.eveningPrayerNote;
      _nextWeekWedPrayerCtrl.text = b.nextWeekWedPrayer;
      _nextWeekFriPrayerCtrl.text = b.nextWeekFriPrayer;
      _nextWeekUshersCtrl.text = b.nextWeekUshers;
      _nextWeekOfferingCommitteeCtrl.text = b.nextWeekOfferingCommittee;
      _nextWeekKitchenServiceCtrl.text = b.nextWeekKitchenService;
      _nextWeekGeneralServiceCtrl.text = b.nextWeekGeneralService;
      _announcementsCtrl.text = b.announcements.join('\n');
      _missionTitleCtrl.text = b.missionTitle;
      _missionContentCtrl.text = b.missionContent;
      _youtubeUrlCtrl.text = b.youtubeUrl;
      _uploadedImageUrls = List<String>.from(b.imageUrls);
    });
  }

  Future<void> _pickAndUploadImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage();
    if (files.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      for (final file in files) {
        final rawBytes = await file.readAsBytes();
        final decoded = img.decodeImage(rawBytes);
        Uint8List uploadBytes = rawBytes;
        if (decoded != null) {
          final resized = decoded.width > 1200
              ? img.copyResize(decoded, width: 1200)
              : decoded;
          uploadBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 80));
        }

        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}.jpg';
        final ref = FirebaseStorage.instance.ref('bulletins/$fileName');
        await ref.putData(uploadBytes, SettableMetadata(contentType: 'image/jpeg'));
        final url = await ref.getDownloadURL();
        _uploadedImageUrls.add(url);
      }
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('활동 사진 압축 업로드가 완료되었습니다.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('이미지 업로드 오류: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveBulletin() async {
    final docId = _dateCtrl.text.trim();
    if (docId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('주일 날짜(YYYY-MM-DD)를 입력해 주세요.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final preacher = _preacherCtrl.text.trim();
      final presider = _presiderCtrl.text.trim().isNotEmpty
          ? _presiderCtrl.text.trim()
          : preacher;

      final bulletin = Bulletin(
        id: docId,
        date: docId,
        volume: _volumeCtrl.text.trim(),
        motto: _mottoCtrl.text.trim(),
        mottoVerse: _mottoVerseCtrl.text.trim(),
        presider: presider,
        callToWorship: _callToWorshipCtrl.text.trim(),
        sundayPrayer: _sundayPrayerCtrl.text.trim(),
        nextWeekPrayer: _nextWeekPrayerCtrl.text.trim(),
        sundayHymn1: _sundayHymn1Ctrl.text.trim(),
        sundayHymn1Lyrics: _sundayHymn1LyricsCtrl.text.trim(),
        sundayScripture: _sundayScriptureCtrl.text.trim(),
        sundayScriptureText: _sundayScriptureTextCtrl.text.trim(),
        sermonSeries: _sermonSeriesCtrl.text.trim(),
        sermonTitle: _sermonTitleCtrl.text.trim(),
        preacher: preacher,
        offeringHymn: _offeringHymnCtrl.text.trim(),
        offeringHymnLyrics: _offeringHymnLyricsCtrl.text.trim(),
        wedHymn1: _wedHymn1Ctrl.text.trim(),
        wedHymn1Lyrics: _wedHymn1LyricsCtrl.text.trim(),
        wedScripture: _wedScriptureCtrl.text.trim(),
        wedScriptureText: _wedScriptureTextCtrl.text.trim(),
        wedTitle: _wedTitleCtrl.text.trim(),
        wedHymn2: _wedHymn2Ctrl.text.trim(),
        wedHymn2Lyrics: _wedHymn2LyricsCtrl.text.trim(),
        fridayHymn: _fridayHymnCtrl.text.trim(),
        fridayPrayer: _fridayPrayerCtrl.text.trim(),
        fridayScripture: _fridayScriptureCtrl.text.trim(),
        fridayTitle: _fridayTitleCtrl.text.trim(),
        eveningPrayerNote: _eveningPrayerNoteCtrl.text.trim(),
        nextWeekWedPrayer: _nextWeekWedPrayerCtrl.text.trim(),
        nextWeekFriPrayer: _nextWeekFriPrayerCtrl.text.trim(),
        nextWeekUshers: _nextWeekUshersCtrl.text.trim(),
        nextWeekOfferingCommittee: _nextWeekOfferingCommitteeCtrl.text.trim(),
        nextWeekKitchenService: _nextWeekKitchenServiceCtrl.text.trim(),
        nextWeekGeneralService: _nextWeekGeneralServiceCtrl.text.trim(),
        announcements: _announcementsCtrl.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        missionTitle: _missionTitleCtrl.text.trim(),
        missionContent: _missionContentCtrl.text.trim(),
        imageUrls: _uploadedImageUrls,
        youtubeUrl: _youtubeUrlCtrl.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('DaebangBulletins')
          .doc(docId)
          .set(bulletin.toMap(), SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$docId 주보가 성공적으로 저장되었습니다.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('주보 저장 실패: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('관리자 로그인'),
              backgroundColor: kNavy,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  margin: const EdgeInsets.all(20),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline, size: 44, color: kNavy),
                        const SizedBox(height: 12),
                        const Text(
                          '대방중앙교회 주보 관리자 인증',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _emailCtrl,
                          decoration: const InputDecoration(
                            labelText: '관리자 이메일',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _pwCtrl,
                          obscureText: true,
                          onSubmitted: (_) => _login(),
                          decoration: const InputDecoration(
                            labelText: '비밀번호',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kNavy,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('로그인'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('주보 및 교회 안내 관리 (Admin v1.3)'),
            backgroundColor: kNavy,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: '로그아웃',
                icon: const Icon(Icons.logout),
                onPressed: () => FirebaseAuth.instance.signOut(),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: const [
                Tab(icon: Icon(Icons.edit_document), text: '1. 주간 주보 등록·수정'),
                Tab(icon: Icon(Icons.settings_applications), text: '2. 교회 기본 안내 수정'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildBulletinManagerTab(),
              _buildChurchInfoEditorTab(),
            ],
          ),
        );
      },
    );
  }

  // SingleChildScrollView를 최외곽에 배치해 바깥 좌우 여백에서도 마우스 휠 스크롤 동작
  Widget _buildBulletinManagerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: _fillSampleData,
                    icon: const Icon(Icons.auto_fix_high, size: 17),
                    label: const Text('샘플 채우기'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              _buildFormCard('1. 표지 및 기본 정보', [
                _buildField(_dateCtrl, '주일 날짜 (문서 ID, 예: 2026-12-06)'),
                _buildField(_volumeCtrl, '주보 호수 (예: 제45권 49호)'),
                _buildField(_mottoCtrl, '교회 표어'),
                _buildField(_mottoVerseCtrl, '표어 성구'),
              ]),

              _buildFormCard('2. 주일 오전 예배 순서 (터치 팝업 본문/가사 포함)', [
                _buildField(_presiderCtrl, '예배 인도자 (축도자 겸용)'),
                _buildField(_callToWorshipCtrl, '* 예배의부름 성구 (예: 요 4:24)'),
                _buildField(_sundayPrayerCtrl, '금주 대표기도자'),
                _buildField(_nextWeekPrayerCtrl, '차주 주일 대표기도자'),
                _buildField(_sundayHymn1Ctrl, '주일 찬양 (예: 122장)'),
                _buildField(_sundayHymn1LyricsCtrl, '주일 찬양 가사 (미입력 시 팝업 버튼 미노출)', maxLines: 3),
                _buildField(_sundayScriptureCtrl, '성경봉독 본문 제목 (예: 눅 2:1~14(신약 89p))'),
                _buildField(_sundayScriptureTextCtrl, '성경봉독 본문 전문 (미입력 시 팝업 버튼 미노출)', maxLines: 4),
                _buildField(_sermonSeriesCtrl, '설교 강해 시리즈 (예: 누가복음(06)/대림절(01))'),
                _buildField(_sermonTitleCtrl, '주일 설교 제목'),
                _buildField(_preacherCtrl, '설교자'),
                _buildField(_offeringHymnCtrl, '헌금과 헌신 찬양 (예: 125장)'),
                _buildField(_offeringHymnLyricsCtrl, '헌금 찬양 가사 (미입력 시 팝업 버튼 미노출)', maxLines: 3),
              ]),

              _buildFormCard('3. 수요 예배 및 금요 기도회', [
                _buildField(_wedHymn1Ctrl, '수요예배 첫찬양'),
                _buildField(_wedHymn1LyricsCtrl, '수요예배 첫찬양 가사 (선택)', maxLines: 2),
                _buildField(_wedScriptureCtrl, '수요예배 성경봉독'),
                _buildField(_wedScriptureTextCtrl, '수요예배 성경 본문 전문 (선택)', maxLines: 3),
                _buildField(_wedTitleCtrl, '수요예배 말씀 제목'),
                _buildField(_wedHymn2Ctrl, '수요예배 끝찬양'),
                _buildField(_wedHymn2LyricsCtrl, '수요예배 끝찬양 가사 (선택)', maxLines: 2),
                const Divider(height: 24),
                _buildField(_fridayHymnCtrl, '금요기도회 찬양 (선택)'),
                _buildField(_fridayPrayerCtrl, '금요기도회 기도 인도'),
                _buildField(_fridayScriptureCtrl, '금요기도회 성경봉독'),
                _buildField(_fridayTitleCtrl, '금요기도회 말씀 제목'),
                _buildField(_eveningPrayerNoteCtrl, '화·목 저녁기도회 안내 문구'),
              ]),

              _buildFormCard('4. 다음 주 봉사 안내표', [
                _buildField(_nextWeekWedPrayerCtrl, '기도 인도 (수요)'),
                _buildField(_nextWeekFriPrayerCtrl, '기도 인도 (금요)'),
                _buildField(_nextWeekUshersCtrl, '안내위원 (예: 이지영 집사)'),
                _buildField(_nextWeekOfferingCommitteeCtrl, '헌금위원 (예: 함미경 권사, 이원태 안수집사)'),
                _buildField(_nextWeekKitchenServiceCtrl, '식당 봉사'),
                _buildField(_nextWeekGeneralServiceCtrl, '일반 봉사'),
              ]),

              _buildFormCard('5. 성도들의 우체통 (교회 소식 · 선교편지 · 미디어)', [
                _buildField(
                  _announcementsCtrl,
                  '교회 소식 (줄바꿈으로 항목 구분, 보조 안내 줄은 맨 앞에 * 입력)',
                  maxLines: 5,
                ),
                _buildField(_missionTitleCtrl, '선교편지 / 칼럼 제목'),
                _buildField(_missionContentCtrl, '선교편지 / 칼럼 본문', maxLines: 5),
                _buildField(_youtubeUrlCtrl, 'YouTube 예배 실황 영상 링크'),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _pickAndUploadImages,
                  icon: const Icon(Icons.photo_library),
                  label: Text(_isUploading ? '압축 및 업로드 중...' : '활동 사진 선택 (자동 압축 업로드)'),
                ),
                if (_uploadedImageUrls.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _uploadedImageUrls.asMap().entries.map((entry) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(entry.value, width: 76, height: 76, fit: BoxFit.cover),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: InkWell(
                              onTap: () => setState(() => _uploadedImageUrls.removeAt(entry.key)),
                              child: Container(
                                color: Colors.black87,
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ]),

              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveBulletin,
                icon: const Icon(Icons.save),
                label: Text(
                  _isSaving ? '저장 중...' : '주보 저장 및 즉시 반영하기',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                '┃ 등록된 주보 목록 (클릭 시 폼으로 불러오기)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kNavy),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('DaebangBulletins')
                    .orderBy('date', descending: true)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox.shrink();
                  final list = snap.data!.docs
                      .map((d) => Bulletin.fromFirestore(d))
                      .toList();
                  return Column(
                    children: list.map((b) {
                      return Card(
                        child: ListTile(
                          title: Text('${b.date} (${b.volume}) - ${b.sermonTitle}'),
                          subtitle: Text('설교: ${b.preacher} | 인도: ${b.presider}'),
                          trailing: IconButton(
                            tooltip: '주보 삭제: ${b.date}',
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('DaebangBulletins')
                                  .doc(b.id)
                                  .delete();
                            },
                          ),
                          onTap: () => _bindBulletinToForm(b),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChurchInfoEditorTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '이곳에서 수정한 내용은 [2. 예배·봉사]의 섬기는 사람들 명단과 [4. 교회안내] 탭 전체에 즉시 반영됩니다.',
                  style: TextStyle(fontSize: 13, color: kNavy, fontWeight: FontWeight.w600),
                ),
              ),
              _buildFormCard('교회 소개 및 등록 안내', [
                _buildField(_churchIntroCtrl, '대방중앙교회 소개', maxLines: 4),
                _buildField(_registrationGuideCtrl, '새가족 등록 안내', maxLines: 3),
              ]),
              _buildFormCard('섬기는 사람들 명단', [
                _buildField(_ministersCtrl, '교역자 (담임목사 · 부목사 · 전도사)', maxLines: 2),
                _buildField(_officersCtrl, '장로 · 안수집사', maxLines: 2),
                _buildField(_missionariesCtrl, '협력 선교사', maxLines: 3),
                _buildField(_supportedOrgsCtrl, '후원 협력 단체', maxLines: 2),
              ]),
              _buildFormCard('예배 시간표 · 헌금 계좌 · 오시는 길', [
                _buildField(_sundayScheduleCtrl, '주일 예배 및 교회학교 시간표', maxLines: 5),
                _buildField(_weekdayScheduleCtrl, '평일 예배 및 기도회 시간표', maxLines: 4),
                _buildField(_offeringAccountCtrl, '온라인 헌금 계좌 정보'),
                _buildField(_addressCtrl, '교회 주소 및 교통편 안내', maxLines: 2),
                _buildField(_phoneAndWebCtrl, '교회 전화번호 및 홈페이지'),
              ]),
              ElevatedButton.icon(
                onPressed: _isSavingChurchInfo ? null : _saveChurchInfo,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  _isSavingChurchInfo ? '저장 중...' : '교회 기본 안내 저장 및 즉시 반영하기',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3C465E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: maxLines > 1,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }
}
