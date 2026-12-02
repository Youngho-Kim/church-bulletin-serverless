# ⛪ 대방중앙교회 온라인 주간 주보 시스템 (Church Digital Bulletin)

> **실사용자 150~200명 규모의 주간 주보 서비스를 위한 Flutter 반응형 웹/앱 및 Firebase 서버리스(Serverless) 프로덕션 시스템 (`v1.3.0`)**

[![Live Demo](https://img.shields.io/badge/Live_Demo-Firebase_Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://church-bulletin-service.web.app)
[![Flutter](https://img.shields.io/badge/Flutter-Web_%26_Mobile-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Backend-Firebase_BaaS-orange?style=for-the-badge&logo=firebase&logoColor=white)](https://firebase.google.com)

---

## 1. 프로젝트 배경 및 목표 (Problem & Goal)

기존 양면 3단 접이식 종이 주보(PDF)는 스마트폰 화면에서 글씨가 작아 가독성이 떨어지고, 매주 인쇄 및 배포에 반복적인 리소스가 소요되었습니다.  
별도의 앱 설치나 회원가입 없이 **카카오톡 링크 클릭만으로 PC와 모바일 모두에서 즉시 열람 가능한 디지털 주보 플랫폼**과, 비개발자 관리자도 매주 5분 내에 주보·예배 영상·교회 기본 안내·활동 사진을 등록할 수 있는 **관리자(Admin) CMS**를 구축했습니다.

### 핵심 설계 목표
* **비용 효율적 서버리스 아키텍처:** 주일 오전에 읽기(Read) 트래픽이 집중되는 스파이크성 워크로드에 맞춰 상시 서버 비용 없이 무료 할당량 내에서 자동 확장되는 Firebase BaaS 채택
* **종이 주보 4면 완벽 이식 & 크로스 디바이스 반응형 UI (`v1.3.0`):** 전통 종이 주보의 4면 구성(1면 주일예배 / 2면 예배·봉사 / 3면 소식·선교 / 4면 교회안내)과 고유 컬러 시스템을 4탭 구조로 이식하고, PC 웹(3단 점선 양식)과 모바일(2단 카드형)을 자동 분기
* **QA 협업을 고려한 설계 (Design for Testability):** QA 조직의 API 및 E2E 회귀 검증을 위한 REST API 명세서, DB 스키마, RBAC 보안 권한 매트릭스 및 버전별 릴리즈 대장 문서화

---

## 2. 시스템 아키텍처 (System Architecture)

```text
+-----------------------------------------------------------------------------------+
|                       [ Client Layer: Flutter Web / Mobile ]                      |
|                                                                                   |
|   +-----------------------------------+     +---------------------------------+   |
|   |   ViewerScreen (성도용 4탭 뷰어)   |     |   AdminScreen (관리자 CMS)       |   |
|   |  - 종이 주보 4면 대응 4탭 전환    |     |  - Firebase Auth 로그인 인증     |   |
|   |    (네이비/버건디/스카이/차콜)    |     |  - 2탭 관리 구조:               |   |
|   |  - ValueNotifier 격리형 독립      |     |    1) 주간 주보 등록·수정       |   |
|   |    YouTube 플레이어 (리프레시 0)  |     |    2) 교회 기본 안내 직접 수정  |   |
|   |  - 성경·찬양·사도신경 터치 팝업   |     |  - 다중 이미지 클라이언트 압축    |   |
|   +-----------------+-----------------+     +--------+---------------+--------+   |
+---------------------|--------------------------------|---------------|------------+
                      | (1) Read Only                  | (2) Auth      | (3) Write
                      | (Unauthenticated)              | (JWT Token)   | (Admin UID)
                      v                                v               v
+-----------------------------------------------------------------------------------+
|                      [ Backend Layer: Google Firebase BaaS ]                      |
|                                                                                   |
|   +-----------------------------+    +----------------------------------------+   |
|   |   Firebase Authentication   |    |            Firebase Hosting            |   |
|   |  - Email/Password 인증      |    |  - 정적 웹 에셋 배포 (build/web)        |   |
|   |  - ID Token (JWT) 발급      |    |  - --pwa-strategy=none (캐시 고착 방지) |   |
|   +--------------+--------------+    +----------------------------------------+   |
|                  |                                                                |
|                  +-----------------------+-----------------------+                |
|                  v                       v                       v                |
|   +-----------------------------+    +----------------------------------------+   |
|   |       Cloud Firestore       |    |            Firebase Storage            |   |
|   |  - DaebangBulletins/{id}    |    |  - bulletins/{timestamp}_{file}.jpg   |   |
|   |  - ChurchSettings/info      |    |  - CORS: Origin[*] GET 허용            |   |
|   |  - Rules: Read(All),        |    |  - Rules: Read(All), Write(Admin UID)  |   |
|   |           Write(Admin UID)  |    |                                        |   |
|   +-----------------------------+    +----------------------------------------+   |
+-----------------------------------------------------------------------------------+
```

---

## 3. 주요 엔지니어링 구현 내용 (`v1.3.0` 기준)

### ① 종이 주보 4면 기반 4탭 구조 & 반응형 레이아웃 (`lib/screens/viewer_screen.dart`)
* **종이 주보 4면 1:1 매핑 및 고유 컬러 시스템 적용:**
  * **1탭 (`주일예배` · 딥 네이비 `#263B7A`):** 표지 히어로 배너(표어·권호·인도자) 및 `* 예배의부름`부터 `* 축도`까지 주일 오전 예배 전체 순서
  * **2탭 (`예배·봉사` · 버건디 `#A84458`):** 수요예배(8단계 전체 순서), 금요기도회(5단계 전체 순서 및 화·목 저녁기도회 안내), 다음 주 봉사 안내표(주일/수요/금요 기도 인도 분리), 섬기는 사람들 명단
  * **3탭 (`소식·선교` · 스카이 블루 `#3275A8`):** 성도들의 우체통(교회 소식 및 `*` 하위 보조 안내 들여쓰기 처리), 선교편지/칼럼, 핀치 줌(`InteractiveViewer`) 지원 2열 활동 사진 갤러리
  * **4탭 (`교회안내` · 차콜 네이비 `#3C465E`):** 교회 소개·새가족 등록 안내, 주일·평일 예배 시간표, 온라인 헌금 계좌 원클릭 복사(`Clipboard`), 찾아오시는 길
* **뷰포트 기반 이원화 레이아웃 (`Width >= 600px` 분기):** PC 웹에서는 전통 종이 주보의 좌·우 고정폭(`110px`) + 정중앙 정렬 제목 + 양측 점선(`Divider`) 리더선을 유지하고, 모바일에서는 2단 카드형으로 자동 전환합니다.

### ② `ValueNotifier` 격리형 독립 YouTube 플레이어 아키텍처
* **상태 격리 설계:** Flutter Web 환경에서 상위 위젯 `setState` 호출 시 HTML `<iframe>`(`HtmlElementView`)이 재마운트되어 영상이 리프레시·정지되는 문제를 해결하기 위해, 탭 상태(`_tabIndexNotifier`)와 영상 재생 상태(`_activeYoutubeUrlNotifier`)를 별도의 `ValueNotifier`와 독립 위젯(`_IsolatedYoutubePlayerCard`)으로 분리했습니다.
* 성도님들이 예배 실황 영상을 재생한 상태에서 하단 4개 탭을 자유롭게 전환해도 영상이 끊기거나 새로고침되지 않습니다.

### ③ 예배 중 즉시 열람 가능한 터치형 본문·가사 팝업 (`BottomSheet`)
* 주일예배의 `* 신앙고백(사도신경)`(내장 전문)과 관리자가 본문·가사를 등록한 `찬양`, `성경봉독`, `헌금찬양` 항목을 터치하면 글자 크기 확대/축소(`가- / 가+`)를 지원하는 읽기 전용 바텀시트가 열립니다. (본문·가사 미등록 항목은 불필요한 터치 배지를 자동 숨김 처리)

### ④ 관리자 CMS 고도화: 교회 기본 안내 직접 수정 UI (`lib/screens/admin_screen.dart`)
* 관리자 로그인 후 `1. 주간 주보 등록·수정`과 `2. 교회 기본 안내 수정` 2개 탭으로 운영할 수 있도록 개선했습니다.
* 개발자나 Firebase 콘솔 도움 없이도 비개발자 관리자가 웹 화면에서 직접 교역자·직분자·선교사 명단, 예배 시간표, 온라인 헌금 계좌, 찾아오시는 길을 수정해 `ChurchSettings/info`에 즉시 반영할 수 있습니다.

---

## 4. 프로덕션 트러블슈팅 (Production Troubleshooting)

| 이슈 구분 | 발생 증상 및 원인 | 해결 방안 (Engineering Solution) |
| :--- | :--- | :--- |
| **외부 이미지 CORS 차단** | 초기 Google Drive 외부 링크 연동 시 Flutter Web CanvasKit 렌더러에서 CORS 정책 위반(`statusCode: 0`) 발생 | 외부 링크 방식을 폐기하고, 클라이언트 자동 압축 후 Firebase Storage에 직접 업로드하는 자체 미디어 파이프라인으로 전환 |
| **Storage 버킷 CORS 정책** | Storage 업로드 성공 후 웹 브라우저에서 썸네일 호출 시 `statusCode: 0` 에러 발생 | Google Cloud Shell에서 `cors.json`을 정의하고 `gsutil cors set` 명령어로 버킷 레벨의 `GET` 요청 CORS 헤더 허용 |
| **동적 텍스트 UI 오버플로우** | 긴 직함 입력 시 우측 고정폭 열 오버플로우 및 모바일 좁은 폭에서의 텍스트 겹침 발생 | `600px` 기준 반응형 분기를 적용하여 PC에서는 정중앙 정렬 3단 점선 양식, 모바일에서는 2단 카드형으로 구조 분리 |
| **웹 인라인 YouTube 전체화면 충돌 (`v1.2.0`)** | 카드 내부 `<iframe>` 자체 전체화면 API 호출 시 브라우저 레이어 충돌 발생 | `showFullscreenButton: false`로 내부 충돌을 차단하고, 카드 우측 상단에 외부 창으로 열리는 `크게 보기` 버튼 분리 |
| **탭 전환 시 YouTube `<iframe>` 리프레시 (`v1.3.0`)** | 탭 전환 `setState` 시 상위 위젯 트리가 재평가되면서 Flutter Web `HtmlElementView`가 재마운트되어 영상 초기화 | 탭 상태와 YouTube 플레이어 상태를 `ValueNotifier` 및 독립 위젯으로 완전 격리하여 탭 전환 시 리빌드 0회 달성 |
| **모바일 바텀시트 가사 하단 잘림 (`v1.3.0`)** | `mainAxisSize: MainAxisSize.min` 내부 스크롤 영역 높이 충돌로 긴 찬송가 가사 하단이 닫기 버튼에 가려짐 | `ConstrainedBox` + `Flexible` + 하단 여백 구조로 변경하여 가사 길이에 관계없이 닫기 버튼 위까지 정상 스크롤되도록 수정 |

---

## 5. 프로젝트 구조 (Directory Structure)

```text
church-bulletin-serverless/
├── docs/
│   ├── 대방교회_온라인_주보_구축_및_트러블슈팅_보고서_v1.3.md
│   ├── 대방교회_온라인_주보_QA_검증_및_API_명세서_v1.3.md
│   └── 대방교회_온라인_주보_릴리즈_및_수정이력_대장_v1.3.md
├── church_bulletin/
│   └── lib/
│       ├── models/
│       │   └── bulletin_model.dart
│       ├── screens/
│       │   ├── viewer_screen.dart
│       │   └── admin_screen.dart
│       ├── firebase_options.example.dart
│       └── main.dart
├── .gitignore
└── README.md
```

---

## 6. 기술 문서 및 QA 핸드오프 산출물 (`docs/`)

* 📄 **[구축 및 트러블슈팅 보고서 (v1.3)](docs/대방교회_온라인_주보_구축_및_트러블슈팅_보고서_v1.3.md):** v1.3.0 릴리즈 노트, 전체 시스템 설계, 구현 상세, 프로덕션 트러블슈팅 8건 요약 및 주간 운영 매뉴얼
* 📄 **[QA 검증 및 API 명세서 (v1.3)](docs/대방교회_온라인_주보_QA_검증_및_API_명세서_v1.3.md):** Firebase REST API 엔드포인트 명세, DB 스키마 정의서(`DaebangBulletins`, `ChurchSettings/info`), RBAC 권한 매트릭스 및 E2E 회귀 테스트 케이스 16종
* 📊 **[버전별 릴리즈 및 수정 이력 대장 (v1.3)](docs/대방교회_온라인_주보_릴리즈_및_수정이력_대장_v1.3.md):** `v1.0.0` ~ `v1.3.0` 세부 변경 이력, 모듈별 집계 및 QA 검증 포인트

---

## 7. 로컬 실행 및 배포 방법 (Build & Deploy)

```bash
# 1. 프로젝트 앱 폴더 이동 및 의존성 패키지 설치
cd church_bulletin
flutter pub get

# 2. 로컬 웹 개발 서버 실행
flutter run -d chrome

# 3. 프로덕션 릴리즈 빌드 (캐시 고착 방지) 및 Firebase Hosting 배포
flutter build web --release --pwa-strategy=none
firebase deploy --only hosting
```