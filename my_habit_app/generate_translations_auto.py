import os
import re
import json
import unicodedata
import requests
import time

# 📁 Thư mục cần quét
TARGET_DIR = "lib/screens"

# 📦 File đầu ra
OUTPUT_VI = "auto_generated_vi.json"
OUTPUT_EN = "auto_generated_en.json"

# API dịch miễn phí
TRANSLATE_URL = "https://libretranslate.com/translate"

# Regex tìm chuỗi text trong dấu nháy
STRING_PATTERN = re.compile(r'["\']([^"\']{2,})["\']')

# Các chuỗi cần bỏ qua
IGNORE_PATTERNS = [
    r'\.tr\(', r'import ', r'package:', r'http', r'assets/',
    r'Image\.', r'context\.', r'Navigator', r'print', r'Icon',
    r'go\(', r'push\(', r'_', r':', r'\+', r';'
]

def should_ignore(line: str) -> bool:
    return any(re.search(pat, line) for pat in IGNORE_PATTERNS)

def normalize_key(text: str) -> str:
    """Chuyển text thành key kiểu snake_case"""
    text = unicodedata.normalize('NFD', text)
    text = ''.join([c for c in text if unicodedata.category(c) != 'Mn'])
    text = re.sub(r'[^a-zA-Z0-9\s]', '', text)
    text = re.sub(r'\s+', '_', text.strip().lower())
    return text[:40]

def translate_text_vi_to_en(text: str) -> str:
    """Gọi API dịch tiếng Việt -> tiếng Anh"""
    try:
        response = requests.post(
            TRANSLATE_URL,
            json={
                "q": text,
                "source": "vi",
                "target": "en",
                "format": "text"
            },
            timeout=10
        )
        if response.status_code == 200:
            return response.json().get("translatedText", text)
        else:
            print(f"⚠️ Lỗi dịch ({response.status_code}): {text}")
            return text
    except Exception as e:
        print(f"⚠️ Lỗi dịch API: {e}")
        return text

def scan_files():
    found_texts = {}
    for root, _, files in os.walk(TARGET_DIR):
        for file in files:
            if not file.endswith(".dart"):
                continue
            path = os.path.join(root, file)
            with open(path, encoding="utf8") as f:
                for line in f:
                    if should_ignore(line):
                        continue
                    for match in STRING_PATTERN.findall(line):
                        text = match.strip()
                        if len(text) < 2 or "{" in text or "}" in text or "/" in text:
                            continue
                        key = normalize_key(text)
                        found_texts[key] = text

    print(f"🔍 Đã phát hiện {len(found_texts)} chuỗi text cần dịch...")

    vi_data = {}
    en_data = {}

    for i, (key, vi_text) in enumerate(found_texts.items(), start=1):
        print(f"({i}/{len(found_texts)}) Dịch: {vi_text}")
        en_text = translate_text_vi_to_en(vi_text)
        vi_data[key] = vi_text
        en_data[key] = en_text
        time.sleep(0.5)  # tránh spam API

    with open(OUTPUT_VI, "w", encoding="utf8") as f:
        json.dump(vi_data, f, ensure_ascii=False, indent=2)

    with open(OUTPUT_EN, "w", encoding="utf8") as f:
        json.dump(en_data, f, ensure_ascii=False, indent=2)

    print(f"✅ Dịch hoàn tất! File tạo ra: {OUTPUT_VI}, {OUTPUT_EN}")

if __name__ == "__main__":
    scan_files()
