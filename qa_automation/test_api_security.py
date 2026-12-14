import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))

import requests
import pytest
from config import PROJECT_ID, API_KEY

BASE_DOCUMENTS_URL = f"https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/databases/(default)/documents"
BULLETINS_URL = f"{BASE_DOCUMENTS_URL}/DaebangBulletins"
SETTINGS_URL = f"{BASE_DOCUMENTS_URL}/ChurchSettings/info"


def get_latest_bulletin():
    url = f"{BULLETINS_URL}?pageSize=1&orderBy=date%20desc&key={API_KEY}"
    res = requests.get(url, timeout=10)
    assert res.status_code == 200, f"Firestore 조회 실패: {res.status_code}, {res.text}"
    docs = res.json().get("documents", [])
    assert len(docs) > 0, "등록된 주보 문서가 0건입니다."
    return docs[0]


def test_sec_01_public_read_access():
    """[TC-SEC-01 / TC-VIEW-01] 비로그인 성도 권한으로 주보 목록 및 ChurchSettings/info 조회 (200 OK)"""
    doc = get_latest_bulletin()
    assert "fields" in doc, "주보 문서에 fields 데이터가 존재하지 않습니다."

    settings_res = requests.get(f"{SETTINGS_URL}?key={API_KEY}", timeout=10)
    assert settings_res.status_code == 200, f"ChurchSettings/info 조회 실패: {settings_res.status_code}"


def test_sec_02_unauthorized_bulletin_patch_blocked():
    """[TC-SEC-02] 비로그인 상태 주보 문서 변조(PATCH) 차단 검증 (403 PERMISSION_DENIED)"""
    target_bulletin = f"{BULLETINS_URL}/9999-12-31?key={API_KEY}"
    patch_res = requests.patch(
        target_bulletin,
        json={"fields": {"sermonTitle": {"stringValue": "보안 침투 테스트"}}},
        timeout=10
    )
    assert patch_res.status_code == 403, f"보안 취약점! 비로그인 주보 PATCH 허용됨: {patch_res.status_code}"


def test_sec_03_unauthorized_bulletin_delete_blocked():
    """[TC-SEC-03] 비로그인 상태 주보 문서 삭제(DELETE) 차단 검증 (403 PERMISSION_DENIED)"""
    target_bulletin = f"{BULLETINS_URL}/9999-12-31?key={API_KEY}"
    delete_res = requests.delete(target_bulletin, timeout=10)
    assert delete_res.status_code == 403, f"보안 취약점! 비로그인 주보 DELETE 허용됨: {delete_res.status_code}"


def test_sec_04_unauthorized_settings_write_blocked():
    """[TC-SEC-04] 비로그인 상태 ChurchSettings/info 변조 차단 검증 (403 PERMISSION_DENIED)"""
    settings_patch_res = requests.patch(
        f"{SETTINGS_URL}?key={API_KEY}",
        json={"fields": {"test": {"stringValue": "hack"}}},
        timeout=10
    )
    assert settings_patch_res.status_code == 403, f"보안 취약점! ChurchSettings 변조 허용됨: {settings_patch_res.status_code}"


def test_sec_05_invalid_api_key_rejected():
    """[TC-SEC-05] 위조된 API Key로 Firebase Auth 인증 시도 시 400 차단 및 쓰기 방어 검증"""
    auth_url = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=INVALID_KEY_12345"
    auth_res = requests.post(
        auth_url,
        json={"email": "test@example.com", "password": "wrongpassword", "returnSecureToken": True},
        timeout=10
    )
    assert auth_res.status_code == 400, f"위조 API Key 인증 요청이 차단되지 않음: {auth_res.status_code}"

    write_res = requests.patch(
        f"{BULLETINS_URL}/9999-12-31?key=INVALID_KEY_12345",
        json={"fields": {"sermonTitle": {"stringValue": "위조 키 변조 테스트"}}},
        timeout=10
    )
    assert write_res.status_code == 403, f"위조 API Key 쓰기 요청이 차단되지 않음: {write_res.status_code}"


def test_sec_06_unauthorized_collection_blocked():
    """[TC-SEC-06] 미등록 임의 Collection 경로 접근 차단 검증 (403 PERMISSION_DENIED)"""
    res = requests.get(f"{BASE_DOCUMENTS_URL}/UnauthorizedCollection?key={API_KEY}", timeout=10)
    assert res.status_code == 403, f"미등록 컬렉션 접근이 차단되지 않음: {res.status_code}"


def test_view_03_04_07_latest_bulletin_schema_and_presider_fallback():
    """[TC-VIEW-03~04 / TC-VIEW-07] 최신 주보 9종 필수 필드 및 presider/preacher 폴백 검증"""
    doc = get_latest_bulletin()
    fields = doc.get("fields", {})

    required_fields = [
        "date", "volume", "sundayPrayer", "nextWeekPrayer",
        "sundayHymn1", "sundayScripture", "sermonTitle", "preacher", "offeringHymn"
    ]
    missing_or_empty = [
        f for f in required_fields
        if not fields.get(f, {}).get("stringValue", "").strip()
    ]
    assert not missing_or_empty, f"최신 주보 필수 항목 누락/공백: {missing_or_empty}"

    presider = fields.get("presider", {}).get("stringValue", "").strip()
    preacher = fields.get("preacher", {}).get("stringValue", "").strip()
    assert (presider or preacher), "예배 인도자(presider)와 설교자(preacher)가 모두 비어 있습니다."


def test_md_03_04_06_attached_images_and_youtube_validity():
    """[TC-MD-03~04 / TC-MD-06] 첨부 Storage 이미지 HTTP 200 및 유튜브 URL 형식 검증"""
    doc = get_latest_bulletin()
    fields = doc.get("fields", {})

    image_values = fields.get("imageUrls", {}).get("arrayValue", {}).get("values", [])
    for img in image_values:
        img_url = img.get("stringValue", "")
        if img_url:
            res = requests.get(img_url, timeout=10)
            assert res.status_code == 200, f"이미지 로드 실패: {img_url} -> {res.status_code}"

    youtube_url = fields.get("youtubeUrl", {}).get("stringValue", "").strip()
    if youtube_url:
        valid_prefixes = (
            "https://youtu.be/",
            "https://www.youtube.com/",
            "https://m.youtube.com/",
            "https://youtube.com/",
        )
        assert youtube_url.startswith(valid_prefixes), f"잘못된 유튜브 URL 형식: {youtube_url}"
