import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))

import os
import pytest
import requests
from playwright.sync_api import sync_playwright
from config import TARGET_URL, PROJECT_ID, API_KEY

ADMIN_EMAIL = os.getenv("ADMIN_EMAIL")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD")

TEST_DATE = "2099-12-31"
TEST_SERMON_TITLE = "[QA자동화] E2E 등록 및 성도화면 교차검증 테스트"


def fill_active_flutter_input(page, text: str):
    """현재 포커스된 Flutter 입력창에 기존 값을 지우고 새 텍스트 입력"""
    page.keyboard.press("Control+A")
    page.keyboard.press("Backspace")
    page.keyboard.type(text)


@pytest.mark.skipif(not (ADMIN_EMAIL and ADMIN_PASSWORD), reason="ADMIN_EMAIL / ADMIN_PASSWORD 미설정")
def test_admin_login_create_verify_and_cleanup():
    """
    [TC-ADM-01 / 02 / 06 / 07 / 12]
    1. 성도 화면 AppBar 우측 끝(1252, 28) 관리자 아이콘 클릭
    2. 이메일/비밀번호 입력 후 Enter 제출로 Firebase Auth 로그인
    3. '샘플 채우기'(1165, 28) 클릭 후 날짜(2099-12-31) 및 테스트 설교 제목 입력
    4. Tab + Space 키로 '주보 저장하기' 버튼 실행 및 Firestore DB 생성 검증
    5. 성도 열람 화면 증적 캡처 후 테스트 주보 삭제(Cleanup)
    """
    is_ci = os.getenv("CI") == "true"
    doc_url = (
        f"https://firestore.googleapis.com/v1/projects/{PROJECT_ID}"
        f"/databases/(default)/documents/DaebangBulletins/{TEST_DATE}?key={API_KEY}"
    )

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=is_ci, slow_mo=0 if is_ci else 300)
        context = browser.new_context(viewport={"width": 1280, "height": 800})
        page = context.new_page()

        try:
            # 1. 성도 화면 접속
            page.goto(TARGET_URL, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_timeout(4500)

            # 2. AppBar 우측 끝 '관리자 페이지' 아이콘 클릭
            page.mouse.click(1252, 28)
            page.wait_for_timeout(1500)

            # 3. 관리자 로그인 (이메일 -> Tab -> 비밀번호 -> Enter)
            page.mouse.click(640, 365)
            page.wait_for_timeout(300)
            fill_active_flutter_input(page, ADMIN_EMAIL)

            page.keyboard.press("Tab")
            page.wait_for_timeout(200)
            fill_active_flutter_input(page, ADMIN_PASSWORD)
            page.keyboard.press("Enter")
            page.wait_for_timeout(3500)

            # 4. 상단 '샘플 채우기' 클릭(x=1165, y=28) -> 전체 18개 필드 자동 채움
            page.mouse.click(1165, 28)
            page.wait_for_timeout(1000)

            # 첫 번째 입력창('주일 날짜 (YYYY-MM-DD)') 클릭 후 TEST_DATE 입력
            page.mouse.click(440, 125)
            page.wait_for_timeout(300)
            fill_active_flutter_input(page, TEST_DATE)

            # Tab 11번 이동하여 정확히 '주일 설교 제목' 칸에 테스트 제목 입력
            for _ in range(11):
                page.keyboard.press("Tab")
            fill_active_flutter_input(page, TEST_SERMON_TITLE)
            page.wait_for_timeout(500)
            page.screenshot(path="qa_artifacts/v1.2_admin_form_filled.png")

            # 5. 설교 제목 이후 Tab 11번 이동하여 '주보 저장하기' 버튼에 포커스 -> Space 실행
            for _ in range(11):
                page.keyboard.press("Tab")
            page.wait_for_timeout(300)
            page.keyboard.press("Space")
            page.wait_for_timeout(3500)

            # 6. Firestore REST API 교차 검증 (관리자 저장 결과가 실제 DB에 반영되었는지 확인)
            res = requests.get(doc_url, timeout=10)
            assert res.status_code == 200, f"관리자 저장 후 Firestore 문서 조회 실패: {res.status_code}"
            saved_title = res.json().get("fields", {}).get("sermonTitle", {}).get("stringValue", "")
            assert saved_title == TEST_SERMON_TITLE, f"저장된 설교 제목 불일치: {saved_title}"

            # 7. 성도 열람 화면 재접속 후 등록된 테스트 주보 노출 및 스크린샷 증적 캡처
            page.goto(TARGET_URL, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_timeout(4500)
            page.screenshot(path="qa_artifacts/v1.2_viewer_after_admin_create.png", full_page=True)

            # 8. 테스트 완료 후 관리자 페이지 재진입하여 테스트 주보(2099-12-31) 삭제(Cleanup)
            page.mouse.click(1252, 28)
            page.wait_for_timeout(2500)
            # 맨 아래 주보 목록의 첫 번째 카드(2099-12-31) 삭제 버튼까지 Tab 이동 후 Space 클릭
            # (주보 저장하기 버튼 다음 위젯이 목록 첫 카드 본문 -> 그 다음이 첫 카드 휴지통 아이콘)
            page.mouse.click(440, 125)
            for _ in range(24):
                page.keyboard.press("Tab")
            page.wait_for_timeout(300)
            page.keyboard.press("Space")
            page.wait_for_timeout(2500)

            # 9. Firestore에서 테스트 문서 완전 삭제 확인
            del_check = requests.get(doc_url, timeout=10)
            assert del_check.status_code == 404, f"테스트 주보 삭제(Cleanup) 미완료: {del_check.status_code}"

        finally:
            browser.close()