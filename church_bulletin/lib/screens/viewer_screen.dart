import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/bulletin_model.dart';
import 'admin_screen.dart';

class ViewerScreen extends StatefulWidget {
  const ViewerScreen({super.key});

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  static const Color kNavy = Color(0xFF263B7A);
  static const Color kGreen = Color(0xFF5C8D3E);
  static const Color kBurgundy = Color(0xFFA84458);
  static const Color kSkyBlue = Color(0xFF3275A8);
  static const Color kCharcoal = Color(0xFF3C465E);
  static const Color kBgLight = Color(0xFFF4F6F9);

  static const String kApostlesCreed =
      '전능하사 천지를 만드신 하나님 아버지를 내가 믿사오며,\n'
      '그 외아들 우리 주 예수 그리스도를 믿사오니,\n'
      '이는 성령으로 잉태하사 동정녀 마리아에게 나시고,\n'
      '본디오 빌라도에게 고난을 받으사, 십자가에 못 박혀 죽으시고,\n'
      '장사한 지 사흘 만에 죽은 자 가운데서 다시 살아나시며,\n'
      '하늘에 오르사, 전능하신 하나님 우편에 앉아 계시다가,\n'
      '저리로서 산 자와 죽은 자를 심판하러 오시리라.\n'
      '성령을 믿사오며, 거룩한 공회와, 성도가 서로 교통하는 것과,\n'
      '죄를 사하여 주시는 것과, 몸이 다시 사는 것과,\n'
      '영원히 사는 것을 믿사옵나이다. 아멘.';

  // 탭 상태와 YouTube 상태를 완전히 독립된 ValueNotifier로 분리
  final ValueNotifier<int> _tabIndexNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String?> _activeYoutubeUrlNotifier = ValueNotifier<String?>(null);

  String? _selectedBulletinId;

  Color _themeColorForTab(int index) {
    switch (index) {
      case 0:
        return kNavy;
      case 1:
        return kBurgundy;
      case 2:
        return kSkyBlue;
      case 3:
      default:
        return kCharcoal;
    }
  }

  @override
  void dispose() {
    _tabIndexNotifier.dispose();
    _activeYoutubeUrlNotifier.dispose();
    super.dispose();
  }

  String? _extractYoutubeId(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;
    return YoutubePlayerController.convertUrlToId(trimmed);
  }

  void _toggleYoutube(String youtubeUrl) {
    if (_activeYoutubeUrlNotifier.value != null) {
      _activeYoutubeUrlNotifier.value = null;
    } else {
      _activeYoutubeUrlNotifier.value = youtubeUrl;
    }
  }

  Future<void> _openExternalUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showReadingBottomSheet({
    required String title,
    required String subtitle,
    required String bodyText,
    required Color accentColor,
  }) {
    final cleanText = bodyText.trim();
    if (cleanText.isEmpty) return;

    double fontSize = 16.5;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.78,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: accentColor,
                                  ),
                                ),
                                if (subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentColor.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: '글자 작게',
                                  visualDensity: VisualDensity.compact,
                                  icon: Text(
                                    '가-',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (fontSize > 13.0) {
                                      setModalState(() => fontSize -= 1.5);
                                    }
                                  },
                                ),
                                IconButton(
                                  tooltip: '글자 크게',
                                  visualDensity: VisualDensity.compact,
                                  icon: Text(
                                    '가+',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (fontSize < 26.0) {
                                      setModalState(() => fontSize += 1.5);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            cleanText,
                            style: TextStyle(
                              fontSize: fontSize,
                              height: 1.7,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: const Text('닫기'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 36,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgLight,
      // AppBar만 탭 색상 변경 시 단독 리빌드
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder<int>(
          valueListenable: _tabIndexNotifier,
          builder: (context, tabIdx, _) {
            return AppBar(
              backgroundColor: _themeColorForTab(tabIdx),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              title: const Text(
                '대방중앙교회 주간 주보',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              actions: [
                IconButton(
                  tooltip: '관리자 페이지',
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('DaebangBulletins')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('등록된 주보가 없습니다. 우측 상단 관리자 아이콘에서 주보를 등록해 주세요.'),
            );
          }

          final bulletins = snapshot.data!.docs
              .map((doc) => Bulletin.fromFirestore(doc))
              .toList();

          Bulletin current = bulletins.first;
          if (_selectedBulletinId != null) {
            final found = bulletins.where((b) => b.id == _selectedBulletinId);
            if (found.isNotEmpty) {
              current = found.first;
            }
          }

          final hasVideo = _extractYoutubeId(current.youtubeUrl) != null;

          // 전체 단일 스크롤: 상단(날짜+독립 유튜브) + 하단(탭 선택기 + 해당 면 콘텐츠)
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  children: [
                    // 1. 상단 날짜 선택 + 예배영상 버튼
                    _buildTopControlBar(bulletins, current, hasVideo),

                    // 2. 완전 독립된 YouTube 플레이어 (탭 변경 시 리빌드 0회)
                    ValueListenableBuilder<String?>(
                      valueListenable: _activeYoutubeUrlNotifier,
                      builder: (context, activeUrl, _) {
                        if (activeUrl == null || activeUrl.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final videoId = _extractYoutubeId(activeUrl);
                        if (videoId == null) return const SizedBox.shrink();

                        return _IsolatedYoutubePlayerCard(
                          key: ValueKey('isolated_yt_$videoId'),
                          videoId: videoId,
                          youtubeUrl: activeUrl,
                          onOpenExternal: () => _openExternalUrl(activeUrl),
                          onClose: () => _activeYoutubeUrlNotifier.value = null,
                        );
                      },
                    ),

                    // 3. 주보 4면 탭 버튼 + 콘텐츠 영역 (이 부분만 탭 클릭 시 교체됨)
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('ChurchSettings')
                          .doc('info')
                          .snapshots(),
                      builder: (context, infoSnap) {
                        final churchInfo = ChurchInfo.fromMap(
                          infoSnap.data?.data() as Map<String, dynamic>?,
                        );

                        return ValueListenableBuilder<int>(
                          valueListenable: _tabIndexNotifier,
                          builder: (context, tabIdx, _) {
                            return Column(
                              children: [
                                _buildTabSelectorBar(tabIdx),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                                  child: _buildSelectedPage(
                                    tabIdx,
                                    current,
                                    churchInfo,
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectedPage(int tabIdx, Bulletin current, ChurchInfo churchInfo) {
    switch (tabIdx) {
      case 0:
        return _buildTab1SundayWorship(current);
      case 1:
        return _buildTab2WorshipAndService(current, churchInfo);
      case 2:
        return _buildTab3NewsAndMission(current);
      case 3:
      default:
        return _buildTab4ChurchGuide(churchInfo);
    }
  }

  Widget _buildTabSelectorBar(int activeIdx) {
    final tabs = [
      ('1. 주일예배', kNavy),
      ('2. 예배·봉사', kBurgundy),
      ('3. 소식·선교', kSkyBlue),
      ('4. 교회안내', kCharcoal),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E0EA)),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isSelected = activeIdx == i;
          final (label, color) = tabs[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => _tabIndexNotifier.value = i,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTopControlBar(
    List<Bulletin> bulletins,
    Bulletin current,
    bool hasVideo,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E0EA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 17, color: kNavy),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: current.id,
                isExpanded: true,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
                items: bulletins.map((b) {
                  final dispDate = b.date.replaceAll('-', '.');
                  final label = b.volume.isNotEmpty
                      ? '$dispDate (${b.volume})'
                      : dispDate;
                  return DropdownMenuItem(value: b.id, child: Text(label));
                }).toList(),
                onChanged: (val) {
                  if (val == null || val == current.id) return;
                  _activeYoutubeUrlNotifier.value = null;
                  setState(() {
                    _selectedBulletinId = val;
                  });
                },
              ),
            ),
          ),
          if (hasVideo) ...[
            const SizedBox(width: 8),
            ValueListenableBuilder<String?>(
              valueListenable: _activeYoutubeUrlNotifier,
              builder: (context, activeUrl, _) {
                final isOpen = activeUrl != null;
                return ElevatedButton.icon(
                  onPressed: () => _toggleYoutube(current.youtubeUrl),
                  icon: Icon(
                    isOpen ? Icons.close : Icons.play_arrow,
                    size: 17,
                  ),
                  label: Text(
                    isOpen ? '영상닫기' : '예배영상',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================================
  // 1면: 주일예배
  // ============================================================================
  Widget _buildTab1SundayWorship(Bulletin b) {
    final dispDate = b.date.replaceAll('-', '.');
    final hasHymn1Lyrics = b.sundayHymn1Lyrics.trim().isNotEmpty;
    final hasScriptureText = b.sundayScriptureText.trim().isNotEmpty;
    final hasOfferingLyrics = b.offeringHymnLyrics.trim().isNotEmpty;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kNavy, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF263B7A), Color(0xFF3955A3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Column(
                  children: [
                    const Text(
                      '하나님을 사랑하고 이웃을 사랑하는 세상의 소금과 빛으로',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '표어 : ${b.motto}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      b.mottoVerse,
                      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: kGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'DCC',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '좋·은·이·웃',
                            style: TextStyle(
                              color: kGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '대방중앙교회',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            '대한예수교장로회  |  담임목사 박건용',
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (b.volume.isNotEmpty)
                          Text(
                            b.volume,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: kNavy,
                            ),
                          ),
                        Text(
                          dispDate,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          '인도 : ${b.presider}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: kNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kNavy,
          title: '주일 오전 예배 (오전 11시)',
          trailing: '인도 : ${b.presider}',
          child: Column(
            children: [
              _buildWorshipItemRow(
                order: '* 예배의부름',
                content: b.callToWorship,
                person: '인 도 자',
              ),
              _buildWorshipItemRow(
                order: '* 송      영',
                content: '찬양하라 내 영혼아, 찬양하라 내 영혼아. \n내 속에 있는 것들아 다 찬양하라.',
                person: '다 함 께',
              ),
              _buildWorshipItemRow(
                order: '* 신 앙 고 백',
                content: '사도신경',
                person: '다 함 께',
                tapHint: '전문 보기',
                onTap: () => _showReadingBottomSheet(
                  title: '사도신경 (신앙고백)',
                  subtitle: '다 함께 일어나 고백합니다',
                  bodyText: kApostlesCreed,
                  accentColor: kNavy,
                ),
              ),
              _buildWorshipItemRow(
                order: '  찬      양',
                content: b.sundayHymn1,
                person: '다 함 께',
                tapHint: hasHymn1Lyrics ? '가사 보기' : null,
                onTap: hasHymn1Lyrics
                    ? () => _showReadingBottomSheet(
                          title: '주일 찬양 — ${b.sundayHymn1}',
                          subtitle: '새찬송가',
                          bodyText: b.sundayHymn1Lyrics,
                          accentColor: kNavy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '  대 표 기 도',
                content: '',
                person: b.sundayPrayer,
              ),
              _buildWorshipItemRow(
                order: '  교제와 광고',
                content: '',
                person: '인 도 자',
              ),
              _buildWorshipItemRow(
                order: '  성 경 봉 독',
                content: b.sundayScripture,
                person: '인 도 자',
                tapHint: hasScriptureText ? '본문 보기' : null,
                onTap: hasScriptureText
                    ? () => _showReadingBottomSheet(
                          title: '성경봉독 — ${b.sundayScripture}',
                          subtitle: '개역개정',
                          bodyText: b.sundayScriptureText,
                          accentColor: kNavy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '  말 씀 선 포',
                content: b.sermonSeries.isNotEmpty
                    ? '[${b.sermonSeries}] ${b.sermonTitle}'
                    : b.sermonTitle,
                person: b.preacher,
                isHighlighted: true,
              ),
              _buildWorshipItemRow(
                order: '* 헌금과헌신',
                content: b.offeringHymn,
                person: '다 함 께',
                tapHint: hasOfferingLyrics ? '가사 보기' : null,
                onTap: hasOfferingLyrics
                    ? () => _showReadingBottomSheet(
                          title: '헌금과 헌신 찬양 — ${b.offeringHymn}',
                          subtitle: '새찬송가',
                          bodyText: b.offeringHymnLyrics,
                          accentColor: kNavy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '* 축      도',
                content: '',
                person: b.presider,
                isLast: true,
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '* 표시에서는 일어서 주십시오',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    '다음 주 기도 : ${b.nextWeekPrayer}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: kNavy,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // 2면: 예배·봉사
  // ============================================================================
  Widget _buildTab2WorshipAndService(Bulletin b, ChurchInfo info) {
    final hasWedHymn1Lyrics = b.wedHymn1Lyrics.trim().isNotEmpty;
    final hasWedHymn2Lyrics = b.wedHymn2Lyrics.trim().isNotEmpty;
    final hasWedScriptureText = b.wedScriptureText.trim().isNotEmpty;

    return Column(
      children: [
        _buildSectionCard(
          headerColor: kBurgundy,
          title: '수요 예배 (오후 7:30)',
          trailing: '인도 : ${b.preacher}',
          child: Column(
            children: [
              _buildWorshipItemRow(
                order: '묵      도',
                content: '',
                person: '다 함 께',
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '찬      양',
                content: b.wedHymn1,
                person: '다 함 께',
                accentColor: kBurgundy,
                tapHint: hasWedHymn1Lyrics ? '가사 보기' : null,
                onTap: hasWedHymn1Lyrics
                    ? () => _showReadingBottomSheet(
                          title: '수요예배 첫찬양 — ${b.wedHymn1}',
                          subtitle: '새찬송가',
                          bodyText: b.wedHymn1Lyrics,
                          accentColor: kBurgundy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '기      도',
                content: '',
                person: '다 함 께',
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '교제와 광고',
                content: '',
                person: '인 도 자',
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '성 경 봉 독',
                content: b.wedScripture,
                person: '인 도 자',
                accentColor: kBurgundy,
                tapHint: hasWedScriptureText ? '본문 보기' : null,
                onTap: hasWedScriptureText
                    ? () => _showReadingBottomSheet(
                          title: '수요예배 성경봉독 — ${b.wedScripture}',
                          subtitle: '개역개정',
                          bodyText: b.wedScriptureText,
                          accentColor: kBurgundy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '말 씀 선 포',
                content: b.wedTitle,
                person: b.preacher,
                accentColor: kBurgundy,
                isHighlighted: true,
              ),
              _buildWorshipItemRow(
                order: '찬      양',
                content: b.wedHymn2,
                person: '다 함 께',
                accentColor: kBurgundy,
                tapHint: hasWedHymn2Lyrics ? '가사 보기' : null,
                onTap: hasWedHymn2Lyrics
                    ? () => _showReadingBottomSheet(
                          title: '수요예배 끝찬양 — ${b.wedHymn2}',
                          subtitle: '새찬송가',
                          bodyText: b.wedHymn2Lyrics,
                          accentColor: kBurgundy,
                        )
                    : null,
              ),
              _buildWorshipItemRow(
                order: '축      도',
                content: '',
                person: b.presider,
                accentColor: kBurgundy,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kBurgundy,
          title: '금요 기도회 (오후 8:30)',
          trailing: '인도 : ${b.preacher}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorshipItemRow(
                order: '찬      양',
                content: b.fridayHymn,
                person: '다 함 께',
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '기      도',
                content: '',
                person: b.fridayPrayer,
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '성 경 봉 독',
                content: b.fridayScripture,
                person: '설 교 자',
                accentColor: kBurgundy,
              ),
              _buildWorshipItemRow(
                order: '말 씀 선 포',
                content: b.fridayTitle,
                person: b.preacher,
                accentColor: kBurgundy,
                isHighlighted: b.fridayTitle.trim().isNotEmpty,
              ),
              _buildWorshipItemRow(
                order: '합 심 기 도',
                content: '',
                person: '다 함 께',
                accentColor: kBurgundy,
                isLast: true,
              ),
              if (b.eveningPrayerNote.isNotEmpty) ...[
                const Divider(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '▪ ${b.eveningPrayerNote}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kBurgundy,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kBurgundy,
          title: '다음 주 봉사 안내',
          child: Table(
            border: TableBorder.all(color: const Color(0xFFE5B8C2), width: 1),
            columnWidths: const {
              0: FlexColumnWidth(1.2),
              1: FlexColumnWidth(2.3),
            },
            children: [
              _buildServiceTableRow('기도 인도 (주일)', b.nextWeekPrayer),
              _buildServiceTableRow('기도 인도 (수요)', b.nextWeekWedPrayer),
              _buildServiceTableRow('기도 인도 (금요)', b.nextWeekFriPrayer),
              _buildServiceTableRow('안내 위원', b.nextWeekUshers.isNotEmpty ? b.nextWeekUshers : '-'),
              _buildServiceTableRow(
                '헌금 위원',
                b.nextWeekOfferingCommittee.isNotEmpty ? b.nextWeekOfferingCommittee : '-',
              ),
              _buildServiceTableRow('식당 봉사', b.nextWeekKitchenService),
              _buildServiceTableRow('일반 봉사', b.nextWeekGeneralService),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kCharcoal,
          title: '섬기는 사람들 (Members)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock('교역자', info.ministers),
              const SizedBox(height: 10),
              _buildInfoBlock('장로 · 안수집사', info.officers),
              const SizedBox(height: 10),
              _buildInfoBlock('협력 선교사', info.missionaries),
              const SizedBox(height: 10),
              _buildInfoBlock('후원 협력 단체', info.supportedOrgs),
            ],
          ),
        ),
      ],
    );
  }

  TableRow _buildServiceTableRow(String label, String value) {
    return TableRow(
      children: [
        Container(
          color: const Color(0xFFFDF2F4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: kBurgundy,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF1E293B)),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // 3면: 소식·선교
  // ============================================================================
  Widget _buildTab3NewsAndMission(Bulletin b) {
    return Column(
      children: [
        _buildSectionCard(
          headerColor: kSkyBlue,
          title: '성도들의 우체통 — 교회 소식',
          child: b.announcements.isEmpty
              ? const Text('등록된 교회 소식이 없습니다.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: b.announcements.map((rawItem) {
                    final trimmed = rawItem.trim();
                    final isSubNote = trimmed.startsWith('*') ||
                        trimmed.startsWith('※') ||
                        trimmed.startsWith('-');

                    if (isSubNote) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 16, bottom: 10),
                        child: Text(
                          trimmed,
                          style: const TextStyle(
                            fontSize: 13.8,
                            height: 1.5,
                            color: Color(0xFF334155),
                          ),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '▪ ',
                            style: TextStyle(
                              color: kSkyBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              trimmed,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 12),

        if (b.missionTitle.isNotEmpty ||
            b.missionContent.isNotEmpty ||
            b.imageUrls.isNotEmpty)
          _buildSectionCard(
            headerColor: kSkyBlue,
            title: b.missionTitle.isNotEmpty ? b.missionTitle : '선교편지 및 칼럼',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (b.imageUrls.isNotEmpty) ...[
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: b.imageUrls.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.25,
                    ),
                    itemBuilder: (context, idx) {
                      final url = b.imageUrls[idx];
                      return GestureDetector(
                        onTap: () => _openFullScreenImage(url),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(url, fit: BoxFit.cover),
                              Positioned(
                                right: 6,
                                bottom: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(
                                    Icons.zoom_in,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                ],
                if (b.missionContent.isNotEmpty)
                  Text(
                    b.missionContent,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.65,
                      color: Color(0xFF1E293B),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // ============================================================================
  // 4면: 교회안내
  // ============================================================================
  Widget _buildTab4ChurchGuide(ChurchInfo info) {
    return Column(
      children: [
        _buildSectionCard(
          headerColor: kCharcoal,
          title: '대방중앙교회는? · 등록안내',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.churchIntro,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
              const Divider(height: 22),
              const Text(
                '┃ 새가족 등록 안내',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                  color: kCharcoal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                info.registrationGuide,
                style: const TextStyle(fontSize: 13.8, height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kCharcoal,
          title: '예배 및 모임 시간 안내',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock('주일 예배 (본당 · 교육관)', info.sundaySchedule),
              const Divider(height: 20),
              _buildInfoBlock('평일 예배 및 기도회', info.weekdaySchedule),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSectionCard(
          headerColor: kNavy,
          title: '온라인 헌금 및 찾아오시는 길',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kNavy.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance, color: kNavy),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '온라인 헌금 계좌 안내',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: kNavy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            info.offeringAccount,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: info.offeringAccount));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('헌금 계좌 정보가 클립보드에 복사되었습니다.')),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('복사'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _buildInfoBlock('교회 위치 (찾아오시는 길)', info.address),
              const SizedBox(height: 10),
              _buildInfoBlock('연락처 및 홈페이지', info.phoneAndWeb),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required Color headerColor,
    required String title,
    String? trailing,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8E0EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '┃ $title',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (trailing != null && trailing.isNotEmpty)
                  Text(
                    trailing,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }

  Widget _buildInfoBlock(String label, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: kNavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.55,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildWorshipItemRow({
    required String order,
    required String content,
    required String person,
    Color accentColor = kNavy,
    bool isHighlighted = false,
    bool isLast = false,
    String? tapHint,
    VoidCallback? onTap,
  }) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final hasTap = onTap != null;

    Widget rowWidget;
    if (isWide) {
      rowWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: isHighlighted ? accentColor.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(
                order,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: accentColor,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade400,
                      thickness: 1,
                      endIndent: 10,
                    ),
                  ),
                  if (content.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Container(
                        padding: hasTap
                            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 3)
                            : const EdgeInsets.symmetric(horizontal: 4),
                        decoration: hasTap
                            ? BoxDecoration(
                                color: const Color(0xFFF0F9FF),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFBAE6FD)),
                              )
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                content,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: (isHighlighted || hasTap)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: hasTap
                                      ? const Color(0xFF0369A1)
                                      : const Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            if (hasTap) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.touch_app, size: 15, color: Color(0xFF0369A1)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade400,
                      thickness: 1,
                      indent: 10,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 110,
              child: Text(
                person,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      rowWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: isHighlighted ? accentColor.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: accentColor,
                  ),
                ),
                Text(
                  person,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (content.isNotEmpty) ...[
              const SizedBox(height: 5),
              Container(
                width: double.infinity,
                padding: hasTap
                    ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                    : const EdgeInsets.only(left: 8),
                decoration: hasTap
                    ? BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      )
                    : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        content,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: (isHighlighted || hasTap)
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: hasTap
                              ? const Color(0xFF0369A1)
                              : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (hasTap) ...[
                      const SizedBox(width: 6),
                      Text(
                        tapHint ?? '보기',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0369A1),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right, size: 17, color: Color(0xFF0369A1)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        if (hasTap)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: rowWidget,
          )
        else
          rowWidget,
        if (!isLast) Divider(height: 1, color: Colors.grey.shade200),
      ],
    );
  }
}

/// 탭 전환 setState와 완전히 분리되어 자체 생명주기를 갖는 YouTube 플레이어 카드
class _IsolatedYoutubePlayerCard extends StatefulWidget {
  final String videoId;
  final String youtubeUrl;
  final VoidCallback onOpenExternal;
  final VoidCallback onClose;

  const _IsolatedYoutubePlayerCard({
    super.key,
    required this.videoId,
    required this.youtubeUrl,
    required this.onOpenExternal,
    required this.onClose,
  });

  @override
  State<_IsolatedYoutubePlayerCard> createState() =>
      _IsolatedYoutubePlayerCardState();
}

class _IsolatedYoutubePlayerCardState extends State<_IsolatedYoutubePlayerCard> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.ondemand_video, color: Colors.redAccent, size: 18),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    '예배 실황 영상 (아래 주보 탭 전환 시에도 재생 유지)',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onOpenExternal,
                  icon: const Icon(Icons.open_in_new, size: 14, color: Colors.white70),
                  label: const Text(
                    '크게 보기',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: YoutubePlayer(controller: _controller),
            ),
          ),
        ],
      ),
    );
  }
}