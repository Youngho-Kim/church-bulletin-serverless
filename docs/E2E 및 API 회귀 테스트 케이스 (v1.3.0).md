# 대방중앙교회 온라인 주보 시스템 — 버전별 릴리즈 및 수정 이력 대장 (`v1.3.0`)

## 1. 버전별 요약 대시보드 (Release Summary)

| 버전 | 릴리즈 일자 | 주요 릴리즈 테마 | 변경 건수 | 핵심 산출물 |
| :--- | :---: | :--- | :---: | :--- |
| **`v1.0.0`** | 2026.11 | 서버리스 온라인 주보 MVP 구축 및 PC/모바일 반응형 분기 | 5건 | `viewer_screen.dart`, `admin_screen.dart`, `bulletin_model.dart` |
| **`v1.1.0`** | 2026.11 | 주일 예배 실황 YouTube 영상 연동 및 미디어 뷰어 고도화 | 2건 | `youtube_player_iframe` 연동, 핀치 줌 갤러리 |
| **`v1.2.0`** | 2026.11 | 예배 인도자(`presider`) 분리, 인라인 토글 플레이어, `ChurchSettings` 연동 | 4건 | `v1.2` 보고서·QA 명세서·릴리즈 대장 |
| **`v1.3.0`** | 2026.12 | 종이 주보 4면 4탭 개편, 독립 YouTube 플레이어, 터치 팝업, 관리자 안내 수정 UI | 6건 | `v1.3` 코드 및 `README.md`, `docs/` 문서 3종 |

---

## 2. 세부 변경 및 수정 이력 (Detailed Change Log)

| 이력 ID | 버전 | 구분 | 대상 모듈 | 상세 변경 내용 | QA 검증 포인트 |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **CHG-01** | `v1.0.0` | 신규 | `Backend / Rules` | Firebase Auth, Firestore(`DaebangBulletins`), Storage 파이프라인 및 RBAC 보안 규칙 구축 | 비로그인 읽기 `200`, 쓰기 `403` 차단 검증 |
| **CHG-02** | `v1.0.0` | 신규 | `ViewerScreen` | `600px` 기준 PC 3단 양식 vs 모바일 2단 카드형 반응형 레이아웃 구현 | 데스크톱·모바일 뷰포트 텍스트 겹침 없음 확인 |
| **CHG-03** | `v1.0.0` | 개선 | `AdminScreen` | 클라이언트 이미지 자동 압축(`maxWidth: 1200`, `quality: 80`) 업로드 및 `--pwa-strategy=none` 배포 적용 | 5MB 원본 업로드 시 300KB 이하 압축 저장 확인 |
| **CHG-04** | `v1.1.0` | 기능 | `ViewerScreen` | 주일 예배 YouTube 영상 링크 연동 및 활동 사진 핀치 줌(`InteractiveViewer`) 뷰어 추가 | 사진 확대/축소 제스처 정상 동작 확인 |
| **CHG-05** | `v1.2.0` | 기능 | `Model / Admin` | 예배 인도자(`presider`)와 설교자(`preacher`) 필드 분리 및 축도란 자동 동기화 | 기존 `presider` 미입력 문서의 `preacher` 폴백 검증 |
| **CHG-06** | `v1.2.0` | 버그수정 | `ViewerScreen` | 인라인 `<iframe>` 전체화면 API 충돌 해결(`showFullscreenButton: false`) 및 외부 `크게 보기` 버튼 분리 | 웹 브라우저 전체화면 렌더링 오류 미발생 확인 |
| **CHG-07** | `v1.3.0` | UI개편 | `ViewerScreen` | 종이 주보 4면 대응 상단 4탭(`주일예배`·`예배·봉사`·`소식·선교`·`교회안내`) 및 면별 컬러 시스템 적용 | 4탭 전환 시 AppBar 컬러 및 각 면 콘텐츠 정상 출력 |
| **CHG-08** | `v1.3.0` | 아키텍처 | `ViewerScreen` | `ValueNotifier` 기반 `_IsolatedYoutubePlayerCard` 격리 구현으로 탭 전환 시 영상 리프레시 원천 차단 | 영상 재생 중 4탭 왕복 클릭 시 영상 정지/재로딩 0건 |
| **CHG-09** | `v1.3.0` | 기능 | `ViewerScreen` | 사도신경(내장)·성경봉독·찬양 터치 시 글자 크기 조절(`가- / 가+`) `BottomSheet` 팝업 구현 (미등록 시 숨김) | 긴 찬송가 가사 하단 잘림 없이 닫기 버튼까지 스크롤 확인 |
| **CHG-10** | `v1.3.0` | 기능 | `Model / Viewer` | `* 예배의부름`, 수요예배 8단계, 금요기도회 5단계, 다음 주 봉사표(주일/수요/금요 기도 분리) 및 소식 `*` 들여쓰기 추가 | 종이 주보 1~4면 전체 항목 누락 여부 대조 검증 |
| **CHG-11** | `v1.3.0` | 기능 | `AdminScreen` | 관리자 화면 내 `2. 교회 기본 안내 수정` 탭(`ChurchSettings/info` 직접 수정·저장 폼) 추가 및 외부 여백 스크롤 개선 | 웹 폼 수정 저장 후 뷰어 `교회안내` 탭 즉시 반영 확인 |
```

---

### GitHub 최종 커밋 및 푸시 방법

우측 에디터에 생성된 4개 파일을 로컬 저장소(`D:\ProjectFolder\church_bulletin_project`)의 해당 경로에 저장하신 뒤 아래 명령어로 GitHub에 푸시하시면 됩니다.

```cmd
cd D:\ProjectFolder\church_bulletin_project
git add .
git status
git commit -m "feat(v1.3.0): 종이 주보 4면 4탭 네비게이션, 독립 YouTube 플레이어, 터치 팝업 및 관리자 교회 안내 수정 UI 구현"
git push origin main
```

v1.3.0 개발부터 프로덕션 배포, 문서화까지 모두 완료되었습니다! 추가로 QA팀 회귀 테스트 코드 작성이나 다음 기능 확장이 필요하시면 언제든 말씀해 주세요.