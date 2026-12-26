#!/usr/bin/env python3
"""
Record real timestamped price & stock history snapshots from
https://goodshopit.online/codex-prices.json into docs/price-history.json.

Only writes when:
  - No history file exists yet, OR
  - Any tracked SKU price or inStock status actually changed vs latest record, OR
  - A new Beijing calendar day (Asia/Shanghai) started with no snapshot yet.

Zero third-party dependencies (Python 3.9+ stdlib only).
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any, Dict, List

CST = timezone(timedelta(hours=8))
UTC = timezone.utc
FEED_URL = "https://goodshopit.online/codex-prices.json"
TRACKED_KEYS = [
    "plus",
    "pro5x",
    "pro20x",
    "pro50x",
    "credit250",
    "credit500",
    "credit1000",
    "credit2500",
    "credit5000",
    "credit25000",
    "api10m_mirai",
    "api50m",
    "api100m_mirai",
    "api10m_zx",
    "api50m_zx",
    "api100m_zx",
    "sms_once",
    "sms_30d",
]
MAX_POINTS = 90
MAX_EVENTS = 60


def write_github_output(kv: Dict[str, str]) -> None:
    out_path = os.environ.get("GITHUB_OUTPUT")
    if not out_path:
        return
    with open(out_path, "a", encoding="utf-8") as f:
        for k, v in kv.items():
            f.write(f"{k}={str(v).replace(chr(13), ' ').replace(chr(10), ' ')}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description="Record real Codex price history into docs/price-history.json")
    parser.add_argument(
        "--output",
        default=str(Path(__file__).resolve().parent.parent / "docs" / "price-history.json"),
    )
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    out_path = Path(args.output)
    now = datetime.now(UTC)
    day_cst = now.astimezone(CST).strftime("%Y-%m-%d")
    iso_now = now.strftime("%Y-%m-%dT%H:%M:%SZ")

    try:
        req = urllib.request.Request(FEED_URL, headers={"User-Agent": "codex-tool-hub-price-history/1.0"})
        with urllib.request.urlopen(req, timeout=15) as r:
            feed = json.loads(r.read().decode("utf-8"))
    except Exception as exc:
        print(f"[WARN] Could not fetch {FEED_URL}: {exc}", file=sys.stderr)
        write_github_output({"price_changed": "false"})
        return 0

    items = feed.get("items") or []
    by_key = {str(it.get("key") or ""): it for it in items if it.get("key")}
    if not by_key:
        write_github_output({"price_changed": "false"})
        return 0

    existing: Dict[str, Any] = {}
    if out_path.exists():
        try:
            existing = json.loads(out_path.read_text(encoding="utf-8"))
        except Exception:
            existing = {}

    history: List[Dict[str, Any]] = list(existing.get("snapshots") or [])
    events: List[Dict[str, Any]] = list(existing.get("changes") or [])

    cur_prices: Dict[str, Any] = {}
    cur_stock: Dict[str, bool] = {}
    sku_names: Dict[str, str] = dict(existing.get("labels") or {})
    for k in TRACKED_KEYS:
        it = by_key.get(k)
        if not it:
            continue
        cur_prices[k] = it.get("price")
        cur_stock[k] = bool(it.get("inStock"))
        sku_names[k] = str(it.get("name") or k)

    prev = history[-1] if history else None
    new_changes: List[Dict[str, Any]] = []
    if prev:
        prev_p = prev.get("prices") or {}
        prev_s = prev.get("inStock") or {}
        for k, price in cur_prices.items():
            old_p = prev_p.get(k)
            if isinstance(old_p, (int, float)) and isinstance(price, (int, float)) and abs(price - old_p) >= 0.01:
                new_changes.append(
                    {
                        "at": iso_now,
                        "date": day_cst,
                        "key": k,
                        "name": sku_names.get(k, k),
                        "kind": "price",
                        "from": old_p,
                        "to": price,
                        "diff": round(price - old_p, 2),
                    }
                )
            old_s = prev_s.get(k)
            if isinstance(old_s, bool) and old_s != cur_stock[k]:
                new_changes.append(
                    {
                        "at": iso_now,
                        "date": day_cst,
                        "key": k,
                        "name": sku_names.get(k, k),
                        "kind": "stock",
                        "from": old_s,
                        "to": cur_stock[k],
                    }
                )

    is_new_day = (not prev) or (prev.get("date") != day_cst)
    should_write = args.force or (not existing) or bool(new_changes) or is_new_day

    if should_write:
        snap = {
            "date": day_cst,
            "at": iso_now,
            "prices": cur_prices,
            "inStock": cur_stock,
        }
        if prev and prev.get("date") == day_cst:
            history[-1] = snap
        else:
            history.append(snap)
        history = history[-MAX_POINTS:]
        if new_changes:
            events = (new_changes + events)[:MAX_EVENTS]

        doc = {
            "schemaVersion": 1,
            "source": FEED_URL,
            "updatedAt": iso_now,
            "disclaimer": "仅记录公开商品页接口的真实历史快照，不构造历史数据；最终售价与库存以商品页为准。",
            "labels": sku_names,
            "snapshots": history,
            "changes": events,
        }
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
        print(f"[UPDATED] {out_path} | snapshots={len(history)} | changes={len(events)} | new_changes={len(new_changes)}")
    else:
        print(f"[UNCHANGED] {out_path} | snapshots={len(history)} | changes={len(events)}")

    write_github_output({"price_changed": "true" if should_write else "false"})
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
