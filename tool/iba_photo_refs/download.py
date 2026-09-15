# -*- coding: utf-8 -*-
"""把 IBA 官网酒图下载到本目录 images/，文件名与 App 的 drink.id 一致。仅供本地手绘对照，不打包进 App。"""

from __future__ import annotations

import html
import io
import json
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = ROOT / "tool" / "iba_cache.json"
OUT = HERE / "images"
MANIFEST = HERE / "manifest.json"
LISTING = "https://iba-world.com/cocktails/all-cocktails/"
UA = "Mozilla/5.0 (compatible; CA-catalog/1.0; local drawing reference)"

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")


def fetch(url: str, retries: int = 4) -> bytes:
    last: Exception | None = None
    for i in range(retries):
        try:
            req = urllib.request.Request(
                url,
                headers={
                    "User-Agent": UA,
                    "Accept": "*/*",
                    "Referer": "https://iba-world.com/cocktails/all-cocktails/",
                },
            )
            with urllib.request.urlopen(req, timeout=40) as resp:
                return resp.read()
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            last = exc
            time.sleep(1.5 * (i + 1))
    raise RuntimeError(f"fetch failed {url}: {last}")


def fetch_html(url: str) -> str:
    return fetch(url).decode("utf-8", "replace")


def strip_tags(raw: str) -> str:
    text = re.sub(r"<[^>]+>", " ", raw)
    text = html.unescape(text)
    return re.sub(r"\s+", " ", text).strip()


def pick_image(block: str) -> str:
    srcset = re.search(r'srcset="([^"]+)"', block, flags=re.I)
    if srcset:
        candidates = []
        for part in srcset.group(1).split(","):
            bits = part.strip().split()
            if not bits:
                continue
            url = html.unescape(bits[0])
            width = 0
            if len(bits) > 1 and bits[1].endswith("w"):
                try:
                    width = int(bits[1][:-1])
                except ValueError:
                    width = 0
            candidates.append((width, url))
        if candidates:
            candidates.sort()
            return candidates[-1][1]
    img = re.search(r'<img[^>]+src="([^"]+)"', block, flags=re.I)
    return html.unescape(img.group(1)) if img else ""


def listing_cards(page_html: str) -> list[dict]:
    cards = []
    for block in re.findall(
        r'<div class="cocktail cocktail-\d+">(.*?)</a>\s*</div>',
        page_html,
        flags=re.S,
    ):
        href = re.search(r'href="(https://iba-world.com/iba-cocktail/[^"]+)"', block)
        name = re.search(r"<h2>(.*?)</h2>", block, flags=re.S)
        if not href or not name:
            continue
        url = href.group(1).rstrip("/") + "/"
        slug = url.rstrip("/").rsplit("/", 1)[-1]
        cards.append(
            {
                "slug": slug,
                "url": url,
                "name_en": strip_tags(name.group(1)),
                "image_url": pick_image(block),
            }
        )
    return cards


def detail_image(page_html: str) -> str:
    og = re.search(r'<meta[^>]+property="og:image"[^>]+content="([^"]+)"', page_html, flags=re.I)
    if og:
        return html.unescape(og.group(1))
    og = re.search(r'<meta[^>]+content="([^"]+)"[^>]+property="og:image"', page_html, flags=re.I)
    if og:
        return html.unescape(og.group(1))
    return pick_image(page_html)


def drink_id(slug: str) -> str:
    # 与 tool/iba_build.py、assets/images/drinks 文件名一致
    safe = re.sub(r"[^a-z0-9]+", "_", slug.lower()).strip("_")
    return f"drink_iba_{safe}"


def legacy_filename(name: str) -> str:
    text = name.replace("’", "'").replace("‘", "'").replace("“", "").replace("”", "")
    text = re.sub(r'[<>:"/\\|?*#]', " ", text)
    text = re.sub(r"\s+", " ", text).strip(" .")
    return text or "untitled"


def save_jpeg(data: bytes, dest: Path) -> None:
    img = Image.open(io.BytesIO(data))
    if img.mode in {"RGBA", "P"}:
        img = img.convert("RGB")
    else:
        img = img.convert("RGB")
    dest.parent.mkdir(parents=True, exist_ok=True)
    img.save(dest, "JPEG", quality=90, optimize=True)


def collect() -> list[dict]:
    names: dict[str, str] = {}
    if CACHE.exists():
        cache = json.loads(CACHE.read_text(encoding="utf-8"))
        for item in cache.get("cocktails") or []:
            names[item["slug"]] = item.get("name_en") or item.get("title") or item["slug"]

    by_slug: dict[str, dict] = {}
    for page in range(1, 8):
        url = LISTING if page == 1 else f"{LISTING}page/{page}/"
        print(f"listing {page}")
        html_page = fetch_html(url)
        cards = listing_cards(html_page)
        if not cards:
            break
        added = 0
        for card in cards:
            if card["slug"] in by_slug:
                continue
            if card["slug"] in names:
                card["name_en"] = names[card["slug"]]
            by_slug[card["slug"]] = card
            added += 1
        if added == 0:
            break
        time.sleep(0.35)

    ordered = list(by_slug.values())
    if names:
        missing = [slug for slug in names if slug not in by_slug]
        for slug in missing:
            ordered.append(
                {
                    "slug": slug,
                    "url": f"https://iba-world.com/iba-cocktail/{slug}/",
                    "name_en": names[slug],
                    "image_url": "",
                }
            )

    for i, card in enumerate(ordered, 1):
        if card.get("image_url"):
            continue
        print(f"[{i}/{len(ordered)}] detail image {card['slug']}")
        try:
            card["image_url"] = detail_image(fetch_html(card["url"]))
        except RuntimeError as exc:
            print("  skip", exc)
        time.sleep(0.35)
    return ordered


def migrate_legacy(dest: Path, name: str) -> None:
    if dest.exists():
        return
    old = OUT / f"{legacy_filename(name)}.jpg"
    if old.exists() and old != dest:
        old.rename(dest)


def main() -> None:
    items = collect()
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for i, card in enumerate(items, 1):
        name = card["name_en"]
        filename = f"{drink_id(card['slug'])}.jpg"
        dest = OUT / filename
        migrate_legacy(dest, name)
        row = {
            "name_en": name,
            "slug": card["slug"],
            "page": card.get("url"),
            "source": card.get("image_url") or "",
            "file": filename,
        }
        if dest.exists() and dest.stat().st_size > 0:
            print(f"[{i}/{len(items)}] skip {filename}")
            rows.append(row)
            continue
        image_url = card.get("image_url") or ""
        if not image_url:
            print(f"[{i}/{len(items)}] no image {name}")
            row["file"] = ""
            rows.append(row)
            continue
        print(f"[{i}/{len(items)}] {filename}")
        try:
            save_jpeg(fetch(image_url), dest)
        except Exception as exc:  # noqa: BLE001
            print("  fail", exc)
            row["file"] = ""
        rows.append(row)
        time.sleep(0.25)

    MANIFEST.write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    ok = sum(1 for r in rows if r.get("file") and (OUT / r["file"]).exists())
    print(f"done {ok}/{len(rows)} -> {OUT}")


if __name__ == "__main__":
    main()
