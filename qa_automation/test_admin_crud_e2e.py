import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))

import os
import re
import pytest
import requests
from playwright.sync_api import sync_playwright
from config import TARGET_URL, PROJECT_ID, API_KEY

ADMIN_EMAIL = os.getenv("ADMIN_EMAIL")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD")

TEST_DATE = "2099-12-31"
TEST_SERMON_TITLE = "[QA자동화] E2E 등록 및 성도화면 교차검증 테스트"
ARTIFACTS_DIR = Path("qa_artifacts")


def enable_flutter_semantics(page, timeout_ms: int = 15000):
    """Flutter Web(CanvasKit) 접근성(Semantics) 트리를 활성화"""
    page.wait_for_selector("flutter-view, flt-glass-pane", timeout=timeout_ms)
    page.evaluate("""() => {
        const direct = document.querySelector('flt-semantics-placeholder');
        if (direct) {
            direct.click();
            return true;
        }
        const glass = document.querySelector('flt-glass-pane');
        if (glass && glass.shadowRoot) {
            const inner = glass.shadowRoot.querySelector('flt-semantics-placeholder');
            if (inner) {
                inner.click();
                return true;
            }
        }
        return false;
    }""")
    page.wait_for_timeout(800)


def fill_active_flutter_input(page, text: str):
    """현재 포커스된 Flutter 입력창에 기존 값을 지우고 새 텍스트 입력 (한글 포함 안전 입력)"""
    page.keyboard.press("Control+A")
    page.keyboard.press("Backspace")
    page.wait_for_timeout(100)
    page.keyboard.insert_text(text)


def scroll_until_visible(page, locator, max_scrolls: int = 24, delta_y: int = 420):
    """Flutter SingleChildScrollView 내부 위젯이 화면 중앙 부근에 노출될 때까지 스크롤"""
    for _ in range(max_scrolls):
        if locator.count() > 0:
            try:
                target = locator.first
                if target.is_visible():
                    box = target.bounding_box()
                    if box and 120 <= box["y"] <= 640:
                        return target
                    # 화면 하단 가장자리에 걸려 있으면 조금 더 스크롤해 중앙으로 이동
                    if box and box["y"] > 640:
                        page.mouse.move(640, 450)
                        page.mouse.wheel(0, 260)
                        page.wait_for_timeout(300)
                        return locator.first
                    return target
            except Exception:
                pass
        page.mouse.move(640, 450)
        page.mouse.wheel(0, delta_y)
        page.wait_for_timeout(350)
    return locator.first


def fill_flutter_field_by_label(page, label_pattern, text: str):
    """Flutter Web Semantics label(aria-label) 기반으로 입력창을 찾아 한글/영문 값 안전 입력"""
    locator = page.get_by_label(label_pattern)
    target = scroll_until_visible(page, locator)
    box = target.bounding_box()
    if box:
        page.mouse.click(box["x"] + box["width"] / 2, box["y"] + box["height"] / 2)
    else:
        target.click(force=True)
    page.wait_for_timeout(300)
    fill_active_flutter_input(page, text)
    page.wait_for_timeout(200)

    # input/textarea DOM 값이 기대값과 다르면 fill()로 재시도
    try:
        current_val = target.input_value(timeout=1000)
        if current_val != text:
            target.fill(text, force=True)
            page.wait_for_timeout(200)
    except Exception:
        pass


def cleanup_test_bulletin_via_api(doc_url: str):
    """테스트 중 예외 발생 시 프로덕션 Firestore에 테스트 문서(2099-12-31)가 남지 않도록 안전 정리"""
    try:
        check = requests.get(doc_url, timeout=10)
        if check.status_code == 404:
            return
        if not (ADMIN_EMAIL and ADMIN_PASSWORD and API_KEY):
            return
        auth_url = f"https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={API_KEY}"
        auth_res = requests.post(
            auth_url,
            json={
                "email": ADMIN_EMAIL,
                "password": ADMIN_PASSWORD,
                "returnSecureToken": True,
            },
            timeout=10,
        )
        if auth_res.status_code == 200:
            id_token = auth_res.json().get("idToken")
            if id_token:
                requests.delete(
                    doc_url,
                    headers={"Authorization": f"Bearer {id_token}"},
                    timeout=10,
                )
    except Exception:
        pass


@pytest.mark.skipif(not (ADMIN_EMAIL and ADMIN_PASSWORD), reason="ADMIN_EMAIL / ADMIN_PASSWORD 미설정")
def test_admin_login_create_verify_and_cleanup():
    """
    [TC-ADM-01 / 02 / 06 / 07 / 12] (Admin v1.3 2탭 UI 대응)
    1. 성도 화면 AppBar '관리자 페이지' 버튼 클릭 (Semantics 기반)
    2. 관리자 이메일/비밀번호 입력 후 로그인 제출
    3. '샘플 채우기' 버튼 클릭 후 날짜(2099-12-31) 및 테스트 설교 제목 입력
    4. '주보 저장 및 즉시 반영하기' 클릭 및 Firestore DB 생성 교차 검증
    5. 성도 열람 화면 증적 캡처 후 관리자 화면에서 테스트 주보 삭제(Cleanup)
    """
    ARTIFACTS_DIR.mkdir(parents=True, exist_ok=True)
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
            # 1. 성도 화면 접속 및 Flutter Semantics 활성화
            page.goto(TARGET_URL, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_timeout(4500)
            enable_flutter_semantics(page)

            # 2. AppBar 우측 '관리자 페이지' 아이콘 클릭
            admin_btn = page.get_by_role("button", name="관리자 페이지")
            if admin_btn.count() > 0:
                admin_btn.first.click(force=True)
            else:
                page.mouse.click(1252, 28)
            page.wait_for_timeout(1500)
            enable_flutter_semantics(page)

            # 3. 관리자 로그인 (이미 로그인 세션이 유지된 경우는 생략)
            email_field = page.get_by_label("관리자 이메일")
            if email_field.count() > 0:
                email_field.first.click(force=True)
                page.wait_for_timeout(200)
                fill_active_flutter_input(page, ADMIN_EMAIL)

                pw_field = page.get_by_label("비밀번호")
                pw_field.first.click(force=True)
                page.wait_for_timeout(200)
                fill_active_flutter_input(page, ADMIN_PASSWORD)
                page.keyboard.press("Enter")
                page.wait_for_timeout(3500)
                enable_flutter_semantics(page)

            # 4. Admin v1.3 '샘플 채우기' 버튼 클릭 -> 전체 필드 자동 채움
            sample_btn = page.get_by_role("button", name="샘플 채우기")
            scroll_until_visible(page, sample_btn, max_scrolls=5).click(force=True)
            page.wait_for_timeout(1000)

            # 주일 날짜(문서 ID) 및 주일 설교 제목 입력 (Semantics label 기반)
            fill_flutter_field_by_label(page, re.compile(r"주일 날짜"), TEST_DATE)
            fill_flutter_field_by_label(page, re.compile(r"주일 설교 제목"), TEST_SERMON_TITLE)
            page.wait_for_timeout(500)
            page.screenshot(path=str(ARTIFACTS_DIR / "v1.3_admin_form_filled.png"))

            # 5. '주보 저장 및 즉시 반영하기' 버튼까지 스크롤 후 클릭
            save_btn = page.get_by_role("button", name=re.compile(r"주보 저장"))
            scroll_until_visible(page, save_btn, max_scrolls=25).click(force=True)
            page.wait_for_timeout(3500)

            # 6. Firestore REST API 교차 검증 (관리자 저장 결과가 실제 DB에 반영되었는지 확인)
            res = requests.get(doc_url, timeout=10)
            assert res.status_code == 200, f"관리자 저장 후 Firestore 문서 조회 실패: {res.status_code}"
            saved_title = res.json().get("fields", {}).get("sermonTitle", {}).get("stringValue", "")
            assert saved_title == TEST_SERMON_TITLE, f"저장된 설교 제목 불일치: {saved_title}"

            # 7. 성도 열람 화면 재접속 후 등록된 테스트 주보 노출 및 스크린샷 증적 캡처
            page.goto(TARGET_URL, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_timeout(4500)
            page.screenshot(
                path=str(ARTIFACTS_DIR / "v1.3_viewer_after_admin_create.png"),
                full_page=True,
            )

            # 8. 테스트 완료 후 관리자 페이지 재진입하여 테스트 주보(2099-12-31) 삭제(Cleanup)
            enable_flutter_semantics(page)
            admin_btn = page.get_by_role("button", name="관리자 페이지")
            if admin_btn.count() > 0:
                admin_btn.first.click(force=True)
            else:
                page.mouse.click(1252, 28)
            page.wait_for_timeout(2500)
            enable_flutter_semantics(page)

            # 하단 '등록된 주보 목록'에서 tooltip='주보 삭제: 2099-12-31' 버튼 탐색 후 클릭
            delete_btn = page.get_by_role("button", name=f"주보 삭제: {TEST_DATE}")
            scroll_until_visible(page, delete_btn, max_scrolls=30).click(force=True)
            page.wait_for_timeout(2500)

            # 9. Firestore에서 테스트 문서 완전 삭제 확인
            del_check = requests.get(doc_url, timeout=10)
            assert del_check.status_code == 404, f"테스트 주보 삭제(Cleanup) 미완료: {del_check.status_code}"

        finally:
            browser.close()
            cleanup_test_bulletin_via_api(doc_url)
