# -*- coding: utf-8 -*-
"""从 IBA 官网抓取公开酒单名与配方骨架，不下载照片。"""

from __future__ import annotations

import html
import json
import re
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / "tool" / "iba_cache.json"
UA = "Mozilla/5.0 (compatible; CA-catalog/1.0; +offline seed builder)"
LISTING = "https://iba-world.com/cocktails/all-cocktails/"
DETAIL = "https://iba-world.com/iba-cocktail/{slug}/"


def fetch(url: str, retries: int = 4) -> str:
    last: Exception | None = None
    for i in range(retries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "text/html"})
            with urllib.request.urlopen(req, timeout=40) as resp:
                return resp.read().decode("utf-8", "replace")
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            last = exc
            time.sleep(1.5 * (i + 1))
    raise RuntimeError(f"fetch failed {url}: {last}")


def strip_tags(raw: str) -> str:
    text = re.sub(r"<br\s*/?>", "\n", raw, flags=re.I)
    text = re.sub(r"</(p|li|h\d|div)>", "\n", text, flags=re.I)
    text = re.sub(r"<[^>]+>", " ", text)
    text = html.unescape(text)
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n+", "\n", text)
    return text.strip()


def listing_cards(page_html: str) -> list[dict]:
    cards = []
    for block in re.findall(
        r'<div class="cocktail cocktail-\d+">(.*?)</a>\s*</div>',
        page_html,
        flags=re.S,
    ):
        href = re.search(r'href="(https://iba-world.com/iba-cocktail/[^"]+)"', block)
        name = re.search(r"<h2>(.*?)</h2>", block, flags=re.S)
        cat = re.search(r'cocktail-category">.*?</i>\s*([^<]+)', block, flags=re.S)
        if not href or not name:
            continue
        url = href.group(1).rstrip("/") + "/"
        slug = url.rstrip("/").rsplit("/", 1)[-1]
        cards.append(
            {
                "slug": slug,
                "url": url,
                "name_en": strip_tags(name.group(1)),
                "era": strip_tags(cat.group(1)) if cat else "",
            }
        )
    return cards


def shortcode_after(page_html: str, heading: str) -> str:
    pat = (
        rf'<h4 class="elementor-heading-title[^"]*">\s*{re.escape(heading)}\s*</h4>'
        r".*?<div class=\"elementor-shortcode\">(.*?)</div>"
    )
    m = re.search(pat, page_html, flags=re.S | re.I)
    return m.group(1) if m else ""


def list_items(raw_html: str) -> list[str]:
    items = [strip_tags(x) for x in re.findall(r"<li>(.*?)</li>", raw_html, flags=re.S)]
    items = [x for x in items if x]
    if items:
        return items
    paras = [strip_tags(x) for x in re.findall(r"<p>(.*?)</p>", raw_html, flags=re.S)]
    return [x for x in paras if x]


def parse_detail(page_html: str) -> dict:
    ingredients = list_items(shortcode_after(page_html, "Ingredients"))
    method_paras = list_items(shortcode_after(page_html, "Method"))
    garnish = list_items(shortcode_after(page_html, "Garnish"))
    method = " ".join(method_paras).strip()
    garnish_text = " ".join(garnish).strip()
    title = ""
    tm = re.search(r"<h1[^>]*>(.*?)</h1>", page_html, flags=re.S)
    if tm:
        title = strip_tags(tm.group(1))
    return {
        "title": title,
        "ingredients": ingredients,
        "method": method,
        "garnish": garnish_text,
    }


def load_cache() -> dict:
    if CACHE.exists():
        return json.loads(CACHE.read_text(encoding="utf-8"))
    return {"cocktails": []}


def save_cache(data: dict) -> None:
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    CACHE.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


def main() -> None:
    cache = load_cache()
    by_slug = {c["slug"]: c for c in cache.get("cocktails", [])}

    listings: list[dict] = []
    seen: set[str] = set()
    for page in range(1, 8):
        url = LISTING if page == 1 else f"{LISTING}page/{page}/"
        print(f"listing {page} {url}")
        try:
            page_html = fetch(url)
        except RuntimeError as exc:
            if page == 1:
                raise
            print("stop listings:", exc)
            break
        cards = listing_cards(page_html)
        if not cards:
            print("empty page, stop")
            break
        new_cards = [c for c in cards if c["slug"] not in seen]
        if not new_cards:
            print("no new cards")
            break
        listings.extend(new_cards)
        seen.update(c["slug"] for c in new_cards)
        time.sleep(0.4)

    print(f"listed {len(listings)} cocktails")
    for i, card in enumerate(listings, 1):
        slug = card["slug"]
        existing = by_slug.get(slug)
        if existing and existing.get("ingredients") and existing.get("method"):
            existing["era"] = card["era"] or existing.get("era", "")
            existing["name_en"] = card["name_en"] or existing.get("name_en", "")
            print(f"[{i}/{len(listings)}] cached {slug}")
            continue
        print(f"[{i}/{len(listings)}] fetch {slug}")
        detail_html = fetch(card["url"])
        detail = parse_detail(detail_html)
        by_slug[slug] = {
            **card,
            **detail,
            "name_en": detail.get("title") or card["name_en"],
        }
        save_cache({"cocktails": list(by_slug.values())})
        time.sleep(0.35)

    ordered = [by_slug[c["slug"]] for c in listings if c["slug"] in by_slug]
    save_cache({"source": LISTING, "count": len(ordered), "cocktails": ordered})
    print(f"saved {len(ordered)} -> {CACHE}")


if __name__ == "__main__":
    main()
