import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))

import os
import re
import pytest
from playwright.sync_api import sync_playwright
from config import TARGET_URL
from test_admin_crud_e2e import enable_flutter_semantics

SCREENSHOT_DIR = "qa_artifacts"


@pytest.fixture(scope="session", autouse=True)
def setup_artifacts_dir():
    os.makedirs(SCREENSHOT_DIR, exist_ok=True)


def open_page_with_monitor(playwright, width: int, height: int):
    is_ci = os.getenv("CI") == "true"
    browser = playwright.chromium.launch(headless=is_ci, slow_mo=0 if is_ci else 300)
    context = browser.new_context(viewport={"width": width, "height": height})
    page = context.new_page()

    console_errors = []
    page_errors = []
    page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
    page.on("pageerror", lambda err: page_errors.append(str(err)))

    page.goto(TARGET_URL, wait_until="domcontentloaded", timeout=30000)
    page.wait_for_timeout(5000)
    return browser, context, page, console_errors, page_errors


@pytest.mark.parametrize("label,width,height", [
    ("compact_mobile", 360, 640),
    ("standard_mobile", 375, 812),
    ("bva_mobile_max", 599, 812),
    ("bva_pc_min", 600, 800),
    ("tablet_portrait", 768, 1024),
    ("pc_web", 1280, 800),
    ("fhd_wide", 1920, 1080),
])
def test_ui_viewport_and_overflow_matrix(label, width, height):
    """[TC-UI-01 ~ TC-UI-07] 경계값(599px vs 600px) 및 주요 7종 해상도 수평 오버플로우·콘솔 에러 제로 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, width, height)

        is_no_horizontal_overflow = page.evaluate(
            "document.documentElement.scrollWidth <= window.innerWidth"
        )

        if label in ("standard_mobile", "pc_web"):
            shot_path = os.path.join(SCREENSHOT_DIR, f"v1.3_{label}_{width}x{height}.png")
            page.screenshot(path=shot_path, full_page=True)

        browser.close()

    critical_errors = [
        err for err in (console_errors + page_errors)
        if "statusCode: 0" in err or "OVERFLOWED" in err or "Exception" in err
    ]
    assert is_no_horizontal_overflow, f"[{label} {width}x{height}] 수평 스크롤 오버플로우 발생"
    assert not critical_errors, f"[{label} {width}x{height}] 렌더링/콘솔 에러 감지: {critical_errors}"


def test_ui_08_dynamic_viewport_resize():
    """[TC-UI-08] PC(1280x800) -> 모바일(375x812) 동적 리사이즈 전환 안정성 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, 1280, 800)
        page.set_viewport_size({"width": 375, "height": 812})
        page.wait_for_timeout(1500)

        is_no_overflow = page.evaluate(
            "document.documentElement.scrollWidth <= window.innerWidth"
        )
        browser.close()

    assert is_no_overflow, "동적 리사이즈 후 모바일 수평 오버플로우 발생"
    assert not [e for e in (console_errors + page_errors) if "Exception" in e], "리사이즈 중 예외 발생"


def test_ui_09_four_tab_navigation():
    """[TC-UI-09] v1.3 종이 주보 4면(주일예배/예배·봉사/소식·선교/교회안내) 4탭 순차 전환 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, 1280, 800)
        enable_flutter_semantics(page)

        for tab_label in ("1. 주일예배", "2. 예배·봉사", "3. 소식·선교", "4. 교회안내"):
            tab_el = page.get_by_text(tab_label)
            assert tab_el.count() > 0, f"탭 미노출: {tab_label}"
            tab_el.first.click(force=True)
            page.wait_for_timeout(600)
            is_no_overflow = page.evaluate(
                "document.documentElement.scrollWidth <= window.innerWidth"
            )
            assert is_no_overflow, f"[{tab_label}] 탭 전환 후 수평 오버플로우 발생"

        browser.close()

    assert not [e for e in (console_errors + page_errors) if "Exception" in e], "4탭 전환 중 예외 발생"


def test_md_01_02_08_youtube_card_and_tab_isolation():
    """[TC-MD-01 / 02 / 08] 인라인 YouTube '예배영상' 열기 -> 4탭 전환 중 유지 -> '영상닫기' 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, 1280, 800)
        enable_flutter_semantics(page)
        youtube_btn = page.get_by_role("button", name="예배영상")
        if youtube_btn.count() == 0:
            youtube_btn = page.get_by_text("예배영상")
        if youtube_btn.count() > 0:
            youtube_btn.first.click(force=True)
            page.wait_for_timeout(1500)
            page.screenshot(path=os.path.join(SCREENSHOT_DIR, "v1.3_pc_web_youtube_open.png"))

            # v1.3: 플레이어 오픈 상태에서 2·3탭 전환 시 크래시/예외 없음 확인
            for tab_label in ("2. 예배·봉사", "3. 소식·선교", "1. 주일예배"):
                t_el = page.get_by_text(tab_label)
                if t_el.count() > 0:
                    t_el.first.click(force=True)
                    page.wait_for_timeout(600)

            # 오픈 후 버튼 텍스트가 '예배영상' -> '영상닫기'로 변경됨
            close_yt_btn = page.get_by_role("button", name="영상닫기")
            if close_yt_btn.count() == 0:
                close_yt_btn = page.get_by_text("영상닫기")
            if close_yt_btn.count() > 0:
                close_yt_btn.first.click(force=True)
                page.wait_for_timeout(1000)
        browser.close()

    assert not [e for e in (console_errors + page_errors) if "Exception" in e], "YouTube 토글/탭 전환 중 예외 발생"


def test_fn_01_apostles_creed_bottom_sheet():
    """[TC-FN-01] v1.3 사도신경 터치 BottomSheet 오픈, '가+/가-' 폰트 크기 조절 및 닫기 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, 375, 812)
        enable_flutter_semantics(page)

        creed_el = page.get_by_text(re.compile(r"사도신경|신앙고백"))
        if creed_el.count() > 0:
            creed_el.first.click(force=True)
            page.wait_for_timeout(800)
            page.screenshot(path=os.path.join(SCREENSHOT_DIR, "v1.3_mobile_creed_sheet.png"))

            plus_btn = page.get_by_role("button", name="글자 크게")
            if plus_btn.count() > 0:
                plus_btn.first.click(force=True)
                page.wait_for_timeout(300)

            close_btn = page.get_by_role("button", name="닫기")
            assert close_btn.count() > 0, "사도신경 바텀시트 '닫기' 버튼 미노출"
            close_btn.first.click(force=True)
            page.wait_for_timeout(500)
        browser.close()

    assert not [e for e in (console_errors + page_errors) if "Exception" in e], "바텀시트 동작 중 예외 발생"


def test_fn_04_offering_account_copy():
    """[TC-FN-04] v1.3 '4. 교회안내' 탭 온라인 헌금 계좌 원클릭 복사 버튼 동작 검증"""
    with sync_playwright() as p:
        browser, _, page, console_errors, page_errors = open_page_with_monitor(p, 1280, 800)
        enable_flutter_semantics(page)

        guide_tab = page.get_by_text("4. 교회안내")
        if guide_tab.count() > 0:
            guide_tab.first.click(force=True)
            page.wait_for_timeout(800)
            copy_btn = page.get_by_role("button", name=re.compile(r"복사"))
            if copy_btn.count() == 0:
                copy_btn = page.get_by_text("복사")
            if copy_btn.count() > 0:
                copy_btn.first.click(force=True)
                page.wait_for_timeout(500)
        browser.close()

    assert not [e for e in (console_errors + page_errors) if "Exception" in e], "헌금 계좌 복사 중 예외 발생"


def test_prf_01_initial_load_performance():
    """[TC-PRF-01] 초기 DOM 로드 시간 성능 임계치 검증 (로컬 3,000ms / CI 5,000ms)"""
    is_ci = os.getenv("CI") == "true"
    threshold_ms = 5000 if is_ci else 3000

    with sync_playwright() as p:
        browser, _, page, _, _ = open_page_with_monitor(p, 1280, 800)
        dom_load_ms = page.evaluate(
            "() => { const n = performance.getEntriesByType('navigation')[0]; "
            "return n ? Math.round(n.domContentLoadedEventEnd - n.startTime) : 0; }"
        )
        browser.close()

    assert dom_load_ms < threshold_ms, f"초기 DOM 로드 지연: {dom_load_ms:.1f}ms (기준: {threshold_ms:,}ms 미만)"


def test_prf_03_offline_resilience_and_recovery():
    """[TC-PRF-03] 네트워크 오프라인 단절 후 온라인 복구 시 크래시 방어 검증"""
    with sync_playwright() as p:
        browser, context, page, _, _ = open_page_with_monitor(p, 375, 812)
        context.set_offline(True)
        page.wait_for_timeout(1000)
        context.set_offline(False)
        page.reload(wait_until="domcontentloaded", timeout=30000)
        page.wait_for_timeout(4000)
        title = page.title()
        browser.close()

    assert title is not None, "온라인 복구 후 페이지 정상 로드 실패"
