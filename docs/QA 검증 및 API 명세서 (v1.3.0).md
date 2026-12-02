# 대방중앙교회 온라인 주보 시스템 — QA 검증 및 API 명세서 (`v1.3.0`)

- **대상 시스템:** `https://church-bulletin-service.web.app`
- **Firestore Project ID:** `church-bulletin-service` (실제 배포 프로젝트 기준)
- **문서 목적:** QA 조직의 REST API 권한 검증, 데이터 스키마 정합성 검증 및 크로스 디바이스 E2E 회귀 테스트 수행 기준 정의

---

## 1. Firestore 데이터 스키마 명세서

### 1.1 `DaebangBulletins/{YYYY-MM-DD}` (주간 주보 컬렉션)

| 필드명 | 타입 | 필수 | 버전 | 설명 및 기본값 |
| :--- | :--- | :---: | :---: | :--- |
| `date` | `string` | Y | `v1.0` | 주일 날짜 (`YYYY-MM-DD`, 정렬 기준) |
| `volume` | `string` | N | `v1.0` | 권·호수 (예: `제45권 49호`) |
| `motto` / `mottoVerse` | `string` | N | `v1.3` | 표지 상단 교회 표어 및 성구 |
| `presider` | `string` | Y | `v1.2` | 예배 인도자 및 축도자 (미입력 시 `preacher` 폴백) |
| `callToWorship` | `string` | N | `v1.3` | `* 예배의부름` 성구 (기본값: `요 4:24`) |
| `sundayPrayer` / `nextWeekPrayer` | `string` | Y | `v1.0` | 금주 및 차주 주일 대표기도자 |
| `sundayHymn1` / `sundayHymn1Lyrics` | `string` | N | `v1.3` | 주일 찬양 및 터치 팝업용 가사 |
| `sundayScripture` / `sundayScriptureText` | `string` | N | `v1.3` | 주일 성경봉독 제목 및 터치 팝업용 본문 |
| `sermonSeries` / `sermonTitle` / `preacher` | `string` | Y | `v1.0` | 설교 강해 시리즈, 설교 제목, 설교자 |
| `offeringHymn` / `offeringHymnLyrics` | `string` | N | `v1.3` | 헌금 찬양 및 터치 팝업용 가사 |
| `wedHymn1` / `wedHymn2` / `wedTitle` / `wedScripture` | `string` | N | `v1.0` | 수요예배 찬양, 성경봉독, 말씀 제목 |
| `wedHymn1Lyrics` / `wedHymn2Lyrics` / `wedScriptureText` | `string` | N | `v1.3` | 수요예배 터치 팝업용 가사 및 성경 본문 |
| `fridayHymn` / `fridayPrayer` / `fridayScripture` / `fridayTitle` | `string` | N | `v1.3` | 금요기도회 순서 필드 |
| `eveningPrayerNote` | `string` | N | `v1.3` | 화·목 저녁기도회 안내 문구 |
| `nextWeekWedPrayer` / `nextWeekFriPrayer` | `string` | N | `v1.3` | 다음 주 수요·금요 기도 인도자 (분리) |
| `nextWeekUshers` / `nextWeekOfferingCommittee` | `string` | N | `v1.3` | 다음 주 안내위원 및 헌금위원 |
| `nextWeekKitchenService` / `nextWeekGeneralService` | `string` | N | `v1.3` | 다음 주 식당 봉사 및 일반 봉사 |
| `announcements` | `array<string>` | N | `v1.0` | 교회 소식 목록 (`*`, `※`, `-` 시작 줄은 하위 들여쓰기 렌더링) |
| `missionTitle` / `missionContent` | `string` | N | `v1.0` | 선교편지/칼럼 제목 및 본문 |
| `imageUrls` | `array<string>` | N | `v1.0` | Firebase Storage 활동 사진 다운로드 URL 목록 |
| `youtubeUrl` | `string` | N | `v1.1` | 주일 예배 실황 YouTube URL |

### 1.2 `ChurchSettings/info` (교회 기본 안내 단일 문서)

| 필드명 | 타입 | 설명 |
| :--- | :--- | :--- |
| `churchIntro` / `registrationGuide` | `string` | 대방중앙교회 소개 및 새가족 등록 안내 |
| `ministers` / `officers` | `string` | 교역자 및 장로·안수집사 명단 |
| `missionaries` / `supportedOrgs` | `string` | 협력 선교사 및 후원 협력 단체 명단 |
| `sundaySchedule` / `weekdaySchedule` | `string` | 주일 및 평일 예배 시간표 |
| `offeringAccount` | `string` | 온라인 헌금 계좌 정보 (원클릭 복사 대상) |
| `address` / `phoneAndWeb` | `string` | 교회 주소 및 연락처·홈페이지 |

---

## 2. RBAC 보안 권한 매트릭스 (Security Rules)

| 리소스 경로 | 비로그인 성도 (Unauthenticated) | 관리자 인증 계정 (`request.auth.uid == ADMIN_UID`) |
| :--- | :---: | :---: |
| `DaebangBulletins/{id}` | `READ (GET, LIST)` 허용 / `WRITE` 차단 (`403`) | `READ, CREATE, UPDATE, DELETE` 전체 허용 |
| `ChurchSettings/info` | `READ (GET)` 허용 / `WRITE` 차단 (`403`) | `READ, CREATE, UPDATE` 허용 |
| `Storage: bulletins/*` | `READ (GET)` 허용 / `WRITE` 차단 (`403`) | `READ, WRITE (image/*)` 허용 |

---

## 3. E2E 및 API 회귀 테스트 케이스 (`v1.3.0`)

| TC ID | 분류 | 테스트 시나리오 | 기대 결과 (Expected Result) |
| :--- | :--- | :--- | :--- |
| **TC-API-01** | 보안/API | 비로그인 상태에서 Firestore `DaebangBulletins` 및 `ChurchSettings/info` `GET` 요청 | `200 OK` 및 정상 JSON 데이터 반환 |
| **TC-API-02** | 보안/API | 비로그인(또는 일반 계정) 토큰으로 `DaebangBulletins` 및 `ChurchSettings/info` `PATCH/DELETE` 요청 | `403 PERMISSION_DENIED` 차단 |
| **TC-UI-01** | 반응형 UI | 데스크톱(`1280x800`) 뷰포트에서 `1. 주일예배` 예배 순서 렌더링 확인 | 좌(`110px`)·중앙 정렬 제목·우(`110px`) 3단 점선 양식 출력 및 오버플로우 0건 |
| **TC-UI-02** | 반응형 UI | 모바일(`390x844`) 뷰포트에서 `1. 주일예배` 예배 순서 렌더링 확인 | 상단(순서-담당자) + 하단(내용) 2단 카드형 자동 전환 |
| **TC-UI-03** | 네비게이션 | 상단 4탭(`1. 주일예배` ~ `4. 교회안내`) 순차 클릭 | 각 면의 콘텐츠 및 AppBar 테마 색상(네이비/버건디/스카이블루/차콜) 즉시 전환 |
| **TC-MD-01** | 미디어 | `▶ 예배영상` 클릭 후 재생 상태에서 `2. 예배·봉사`, `3. 소식·선교` 탭으로 전환 | YouTube 플레이어가 리프레시되거나 정지되지 않고 연속 재생 유지 |
| **TC-MD-02** | 미디어 | 영상 카드 우측 상단 `크게 보기` 및 `X` 닫기 버튼 클릭 | 새 창 YouTube 열림 및 플레이어 닫힘·컨트롤러 정상 해제 |
| **TC-FN-01** | 터치 팝업 | `* 신앙고백 (사도신경)` 및 가사/본문이 등록된 `찬양`·`성경봉독` 클릭 | 바텀시트 오픈 및 `가- / 가+` 폰트 크기 조절, 긴 가사 끝까지 스크롤 가능 |
| **TC-FN-02** | 터치 팝업 | 가사 또는 성경 본문이 미등록된 항목 확인 | 터치 배지 미노출 및 클릭 시 빈 팝업 열리지 않음 |
| **TC-FN-03** | 소식 렌더링 | `3. 소식·선교` 탭에서 `*`로 시작하는 하위 안내 줄 렌더링 확인 | 새 네모 불릿(`▪`) 없이 앞 항목 아래 들여쓰기 적용 |
| **TC-FN-04** | 교회안내 | `4. 교회안내` 탭에서 온라인 헌금 계좌 `복사` 버튼 클릭 | 클립보드에 계좌번호 복사 및 스낵바 알림 출력 |
| **TC-AD-01** | 관리자 CMS | 관리자 로그인 후 `2. 교회 기본 안내 수정` 탭에서 헌금 계좌·시간표 수정 저장 | Firestore `ChurchSettings/info` 갱신 및 뷰어 `4. 교회안내` 탭 즉시 반영 |