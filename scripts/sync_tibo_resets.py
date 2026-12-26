#!/usr/bin/env python3
"""
Auto-sync Tibo (@thsottiaux) / OpenAI Codex official reset announcements,
scheduled upcoming resets, active watch signals, OpenAI status, and Chinese
tech news into docs/tibo-resets.json, with:
  - Strict epistemic source tiering: official | observed | forecast
  - Strict auto-expiry for past scheduled windows (>2h) & expired watch signals
  - Static SSR HTML injection into docs/tibo-reset/index.html (on real changes only)
  - Selective sitemap.xml <lastmod> update for /tibo-reset/ (no changefreq/priority)

Primary structured data source:
  Data from GPT Resets (https://gpt-resets.com/) — CC BY 4.0
Zero third-party dependencies (Python 3.9+ stdlib only).
"""

from __future__ import annotations

import argparse
import email.utils
import html as html_lib
import json
import os
import re
import sys
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

CST = timezone(timedelta(hours=8))
UTC = timezone.utc

REPO_SLUG = os.environ.get(
    "GITHUB_REPOSITORY",
    "betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh",
)
REPO_OWNER = REPO_SLUG.split("/", 1)[0]
USER_AGENT = f"codex-cli-guide-tibo-sync/2.0 (+https://github.com/{REPO_SLUG})"

GPT_RESETS_STATUS_URL = "https://gpt-resets.com/api/v1/status"
GPT_RESETS_DATA_URL = "https://gpt-resets.com/data/resets.json"
OPENAI_SUMMARY_URL = "https://status.openai.com/api/v2/summary.json"
GOOGLE_NEWS_ZH_RSS = (
    "https://news.google.com/rss/search?"
    "q=tibo+codex+%E9%87%8D%E7%BD%AE&hl=zh-CN&gl=CN&ceid=CN:zh-Hans"
)

SUBMIT_ISSUE_URL = (
    f"https://github.com/{REPO_SLUG}/issues/new?"
    "title=%5BTibo%E9%87%8D%E7%BD%AE%E9%A2%84%E5%91%8A%5D%20&"
    "body=%E5%85%AC%E5%91%8A%E6%97%B6%E9%97%B4%EF%BC%88%E5%8C%97%E4%BA%AC%E6%97%B6%E9%97%B4%EF%BC%8C%E5%A6%82%202026-12-27%2008%3A00%EF%BC%89%EF%BC%9A%0A"
    "%E5%AE%98%E6%96%B9%E5%8E%9F%E6%96%87%E9%93%BE%E6%8E%A5%EF%BC%88X%20%2F%20OpenAI%EF%BC%89%EF%BC%9A%0A"
    "%E8%A6%86%E7%9B%96%E5%A5%97%E9%A4%90%EF%BC%88Plus%2FPro%2FBusiness%EF%BC%89%EF%BC%9A%0A"
    "%E9%87%8D%E7%BD%AE%E7%B1%BB%E5%9E%8B%EF%BC%88%E5%85%A8%E5%B1%80%E9%87%8D%E7%BD%AE%20%2F%20%E5%82%A8%E5%A4%87%E9%87%8D%E7%BD%AE%E5%8D%A1%20%2F%20%E9%A2%9D%E5%BA%A6%E7%BF%BB%E5%80%8D%EF%BC%89%EF%BC%9A"
)

SSR_START = "<!-- TIBO_SSR_START -->"
SSR_END = "<!-- TIBO_SSR_END -->"


def parse_iso(ts: Optional[str]) -> Optional[datetime]:
    if not ts or not isinstance(ts, str):
        return None
    s = ts.strip()
    if s.endswith("Z"):
        s = s[:-1] + "+00:00"
    try:
        dt = datetime.fromisoformat(s)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=UTC)
        return dt.astimezone(UTC)
    except ValueError:
        return None


def fmt_cst(dt: Optional[datetime], short: bool = False) -> str:
    if not dt:
        return ""
    c = dt.astimezone(CST)
    if short:
        return c.strftime("%m-%d %H:%M") + "（北京时间）"
    return c.strftime("%Y-%m-%d %H:%M") + "（北京时间）"


def fmt_iso_z(dt: Optional[datetime]) -> Optional[str]:
    if not dt:
        return None
    return dt.astimezone(UTC).strftime("%Y-%m-%dT%H:%M:%SZ")


def http_get_text(
    url: str,
    timeout: int = 15,
    extra_headers: Optional[Dict[str, str]] = None,
) -> str:
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json, application/xml, text/xml, */*"}
    if extra_headers:
        headers.update(extra_headers)
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read().decode("utf-8", errors="replace")


def http_get_json(
    url: str,
    timeout: int = 15,
    extra_headers: Optional[Dict[str, str]] = None,
) -> Any:
    return json.loads(http_get_text(url, timeout=timeout, extra_headers=extra_headers))


def translate_scope(scope: Optional[str]) -> str:
    if not scope:
        return "Plus / Pro / Business（以官方实际生效范围为准）"
    low = scope.strip().lower()
    mapping = {
        "all": "全部符合条件付费用户（Plus / Pro / Business）",
        "everyone's accounts": "全量符合条件账号（Plus / Pro / Business）",
        "paid plans": "付费套餐（Plus / Pro / Business）",
        "some accounts": "部分账号（社区实测观测）",
        "subset": "定向范围（如指定 Business 团队 / 特定批次）",
        "pro": "ChatGPT Pro 订阅用户",
        "plus": "ChatGPT Plus 订阅用户",
        "business": "ChatGPT Business 团队",
        "not stated": "符合条件付费用户（原帖未单独限定档位）",
    }
    if low in mapping:
        return mapping[low]
    if "pro plans" in low and "5-hour" in low:
        return "Pro 套餐（无 5 小时上限 · 10x/20x/50x Plus 倍率）"
    if "pro" in low and "business" in low:
        return "Pro 与 Business 套餐"
    return scope


def classify_event(item: Dict[str, Any]) -> Tuple[str, str, str, str]:
    """Return (type, typeLabel, sourceTier, sourceTierLabel)."""
    kind = (item.get("kind") or "reset").lower()
    rtype = (item.get("reset_type") or "").lower()
    announced = bool(item.get("announced", True))
    src_type = str((item.get("source") or {}).get("type") or "").lower()
    is_official = announced and src_type in ("x_post", "official", "openai")
    tier = "official" if is_official else "observed"
    tier_label = "官方确认" if tier == "official" else "社区实测"

    if kind == "policy":
        return "multiplier", "倍率 / 规则调整", tier, tier_label
    if not announced:
        return "unannounced", "未官宣重置", "observed", "社区实测"
    if rtype == "banked":
        return "banked", "储备重置卡", tier, tier_label
    return "global", "全局重置", tier, tier_label


def build_event_title_and_summary(item: Dict[str, Any], ev_type: str) -> Tuple[str, str]:
    text = re.sub(r"\s+", " ", str(item.get("text") or "")).strip()
    low = text.lower()
    dt = parse_iso(item.get("announced_at"))
    date_cn = dt.astimezone(CST).strftime("%m月%d日") if dt else "近期"
    author = ((item.get("source") or {}).get("author") or "").strip()
    who = f"Tibo（@{author}）" if author.lower() == "thsottiaux" else (f"@{author}" if author else "社区观测")

    if ev_type == "unannounced":
        title = f"{date_cn} 社区实测未官宣 Codex 额度重置"
        summary = "多位用户监测到周额度自动归零刷新，官方未提前单独发帖公告；建议直接打开 Codex /usage 或本地 sessions 核对。"
    elif ev_type == "banked":
        if "billing mistake" in low or "mistake" in low or "discount" in low:
            title = f"{date_cn} 计费误差补偿：全量发放储备重置卡（Banked Reset）"
            summary = f"{who} 确认新模型上线初期存在计费偏差，向受影响用户补偿发放可自主核销的储备重置卡。"
        elif "business" in low:
            title = f"{date_cn} ChatGPT Business 团队定向发放储备重置卡（Banked Reset）"
            summary = f"{who} 宣布向符合条件的 Business 团队发放可手动兑换的储备重置卡及相关加速权益。"
        else:
            title = f"{date_cn} 官方激活储备重置卡（Banked Reset）"
            summary = f"{who} 宣布储备重置卡已推送至符合条件账号，可在 Usage 设置或 CLI /usage 中按需手动兑换。"
    elif ev_type == "multiplier":
        if "3x" in low and "permanent" in low:
            title = f"{date_cn} 官方确认 GPT-6.3 Astra 付费档位 3x 额度倍率为永久生效"
            summary = f"{who} 在 X 回复确认，GPT-6.3 Astra 相对旧模型的 3 倍用量倍率属于长期规则而非一次性短促活动。"
        elif "3x" in low:
            title = f"{date_cn} GPT-6.3 Astra 上线：付费档位推出 3x 用量倍率"
            summary = f"{who} 公布新模型发布福利，付费档位（Plus/Pro/Business）获得 3 倍额度倍率。"
        elif "no 5-hour" in low or "doubled" in low or "2x" in low:
            title = f"{date_cn} Pro / Business 配额规则与高倍率档位更新"
            summary = f"{who} 明确 Pro 档位无 5 小时窗口限制及对应倍率/翻倍配额调整。"
        else:
            title = f"{date_cn} OpenAI / Codex 额度与模型政策更新"
            summary = f"{who} 发布 Codex 计费或模型配额规则更新，详情可点击下方官方原帖核对。"
    else:
        if "second reset" in low or "holiday" in low or "christmas" in low:
            title = f"{date_cn} 圣诞假期 Codex 全局重置落地（并预告二次重置）"
            summary = f"{who} 确认首轮圣诞全局重置已基本生效，并提前预告次日美西时间下午 4 点（北京时间次日早 8 点）前推送第二轮重置。"
        elif "astra" in low:
            title = f"{date_cn} GPT-6.3 Astra 发布日 Codex 全局额度重置"
            summary = f"{who} 配合 GPT-6.3 Astra 正式发版触发全量额度重置，方便付费用户第一时间体验新模型。"
        elif "weekend" in low or "100%" in low:
            title = f"{date_cn} 周末 Codex 全局额度重置（回满 100%）"
            summary = f"{who} 宣布面向付费用户推送全局额度重置，5 小时与周限额同步刷新。"
        elif "reset again" in low or "tomorrow" in low:
            title = f"{date_cn} 连续双日 Codex 全局重置推送"
            summary = f"{who} 确认本轮全局重置全部传播完成，并预告次日继续执行一轮重置。"
        else:
            title = f"{date_cn} Tibo 确认 Codex 全局额度重置生效"
            summary = f"{who} 确认本轮全局重置已触发并推送至符合条件的付费账号。"

    return title, summary


def build_events(raw_resets: List[Dict[str, Any]], limit: int = 16) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    seen_ids = set()
    for item in raw_resets:
        if len(out) >= limit:
            break
        ev_id = str(item.get("id") or "")
        if ev_id and ev_id in seen_ids:
            continue
        kind = (item.get("kind") or "reset").lower()
        text = re.sub(r"\s+", " ", str(item.get("text") or "")).strip()
        if kind == "policy" and text.startswith("@") and "permanent" not in text.lower() and "doubled" not in text.lower():
            continue

        ev_type, type_label, source_tier, source_tier_label = classify_event(item)
        dt = parse_iso(item.get("announced_at"))
        date_str = dt.astimezone(CST).strftime("%Y-%m-%d") if dt else str(item.get("announced_at") or "")[:10]
        src = item.get("source") or {}
        author = src.get("author")
        src_url = src.get("url") or item.get("permalink") or "https://x.com/thsottiaux"
        src_label = f"@{author}" if author else ("社区实测 · GPT Resets" if source_tier == "observed" else "官方记录")
        title, summary = build_event_title_and_summary(item, ev_type)

        out.append(
            {
                "id": ev_id or f"{date_str}-{len(out)}",
                "date": date_str,
                "announcedAt": fmt_iso_z(dt),
                "announcedAtCst": fmt_cst(dt) if dt else date_str,
                "type": ev_type,
                "typeLabel": type_label,
                "sourceTier": source_tier,
                "sourceTierLabel": source_tier_label,
                "announced": bool(item.get("announced", True)),
                "title": title,
                "scope": translate_scope(item.get("scope")),
                "summary": summary,
                "originalText": text[:280],
                "sourceLabel": src_label,
                "sourceUrl": src_url,
                "permalink": item.get("permalink") or "https://gpt-resets.com/",
            }
        )
        if ev_id:
            seen_ids.add(ev_id)
    return out


def fetch_openai_status() -> Dict[str, Any]:
    try:
        data = http_get_json(OPENAI_SUMMARY_URL, timeout=12)
        st = data.get("status") or {}
        incidents = [
            {
                "name": str(inc.get("name") or "")[:140],
                "status": str(inc.get("status") or ""),
                "impact": str(inc.get("impact") or ""),
                "url": str(inc.get("shortlink") or "https://status.openai.com/"),
            }
            for inc in (data.get("incidents") or [])[:3]
        ]
        return {
            "indicator": str(st.get("indicator") or "none"),
            "description": str(st.get("description") or "All Systems Operational"),
            "activeIncidents": incidents,
        }
    except Exception:
        return {"indicator": "unknown", "description": "暂未获取到 OpenAI 状态", "activeIncidents": []}


def fetch_chinese_news(limit: int = 5) -> List[Dict[str, Any]]:
    try:
        xml_text = http_get_text(GOOGLE_NEWS_ZH_RSS, timeout=12)
        root = ET.fromstring(xml_text)
        parsed: List[Tuple[datetime, Dict[str, Any]]] = []
        seen_titles = set()
        for it in root.findall(".//item"):
            raw_title = (it.findtext("title") or "").strip()
            link = (it.findtext("link") or "").strip()
            pub_raw = (it.findtext("pubDate") or "").strip()
            src_el = it.find("source")
            source = (src_el.text or "").strip() if src_el is not None and src_el.text else "科技媒体"
            if not raw_title or not link:
                continue
            clean_title = raw_title
            if source and clean_title.endswith(f" - {source}"):
                clean_title = clean_title[: -(len(source) + 3)].strip()
            low = clean_title.lower()
            if not any(k in low for k in ("tibo", "codex", "重置", "openai", "额度")):
                continue
            if clean_title in seen_titles:
                continue
            seen_titles.add(clean_title)
            try:
                dt = email.utils.parsedate_to_datetime(pub_raw)
                if dt.tzinfo is None:
                    dt = dt.replace(tzinfo=UTC)
                dt = dt.astimezone(UTC)
            except Exception:
                dt = datetime(1970, 1, 1, tzinfo=UTC)
            parsed.append(
                (
                    dt,
                    {
                        "title": clean_title[:120],
                        "source": source[:32],
                        "publishedAt": fmt_iso_z(dt),
                        "date": dt.astimezone(CST).strftime("%Y-%m-%d") if dt.year > 2000 else "",
                        "url": link,
                    },
                )
            )
        parsed.sort(key=lambda pair: pair[0], reverse=True)
        return [item for _, item in parsed[:limit]]
    except Exception:
        return []


def fetch_maintainer_override(now: datetime) -> Optional[Dict[str, Any]]:
    url = (
        f"https://api.github.com/repos/{REPO_SLUG}/issues?"
        f"state=open&creator={urllib.parse.quote(REPO_OWNER)}&per_page=10&sort=updated&direction=desc"
    )
    headers: Dict[str, str] = {"Accept": "application/vnd.github+json"}
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    try:
        issues = http_get_json(url, timeout=10, extra_headers=headers)
        if not isinstance(issues, list):
            return None
        for iss in issues:
            if iss.get("pull_request"):
                continue
            author = ((iss.get("user") or {}).get("login") or "").lower()
            if author != REPO_OWNER.lower():
                continue
            title = str(iss.get("title") or "").strip()
            labels = {str(lb.get("name") or "").lower() for lb in (iss.get("labels") or [])}
            is_pin = "tibo-pin" in labels or title.startswith("[Tibo重置预告]") or title.startswith("[置顶公告]")
            if not is_pin:
                continue
            clean_title = re.sub(r"^\[(Tibo重置预告|置顶公告)\]\s*", "", title).strip() or title
            body = str(iss.get("body") or "").strip()
            starts_at_iso = None
            starts_at_cst = ""
            m_time = re.search(r"(20\d{2}-\d{2}-\d{2})[ T](\d{2}:\d{2})", body)
            if m_time:
                try:
                    dt_cst = datetime.strptime(f"{m_time.group(1)} {m_time.group(2)}", "%Y-%m-%d %H:%M").replace(tzinfo=CST)
                    # Auto-expire manual scheduled pin 6h past its stated time
                    if dt_cst.astimezone(UTC) < now - timedelta(hours=6):
                        continue
                    starts_at_iso = fmt_iso_z(dt_cst)
                    starts_at_cst = fmt_cst(dt_cst)
                except ValueError:
                    pass
            m_url = re.search(r"https?://(?:x\.com|twitter\.com|openai\.com|chatgpt\.com|help\.openai\.com)[^\s)\]]+", body)
            src_url = m_url.group(0) if m_url else str(iss.get("html_url") or "")
            summary_lines = [ln.strip() for ln in body.splitlines() if ln.strip() and not ln.strip().startswith("#")]
            detail = " ".join(summary_lines)[:260] or "维护者手动置顶的官方重置活动预告，点击链接核对原帖详情。"
            return {
                "issueNumber": iss.get("number"),
                "title": clean_title[:120],
                "detail": detail,
                "startsAt": starts_at_iso,
                "startsAtCst": starts_at_cst,
                "sourceUrl": src_url,
                "issueUrl": str(iss.get("html_url") or ""),
                "updatedAt": str(iss.get("updated_at") or ""),
            }
    except Exception:
        return None
    return None


def build_secondary_watch(active_watch: Optional[Dict[str, Any]], now: datetime) -> Optional[Dict[str, Any]]:
    if not active_watch:
        return None
    exp = parse_iso(active_watch.get("expires_at"))
    # Strict auto-expiry: drop expired watch signals
    if exp and exp <= now:
        return None
    level = str(active_watch.get("level") or "elevated").lower()
    level_cn = "强烈信号" if level == "strong" else "升温预警"
    hints = []
    for h in (active_watch.get("episode_hints") or [])[-3:]:
        h_dt = parse_iso(h.get("observed_at"))
        hints.append(
            {
                "text": str(h.get("text") or "")[:200],
                "url": str(h.get("tweet_url") or "https://x.com/thsottiaux"),
                "author": "@" + str(h.get("author") or "thsottiaux"),
                "observedAtCst": fmt_cst(h_dt, short=True) if h_dt else "",
            }
        )
    return {
        "level": level,
        "levelLabel": level_cn,
        "sourceTier": "observed",
        "sourceTierLabel": "社区监测信号（非官方定档）",
        "text": str(active_watch.get("text") or "")[:220],
        "tweetUrl": str(active_watch.get("tweet_url") or "https://x.com/thsottiaux"),
        "author": "@" + str(active_watch.get("author") or "thsottiaux"),
        "expiresAt": fmt_iso_z(exp),
        "expiresAtCst": fmt_cst(exp, short=True) if exp else "",
        "hints": hints,
    }


def compute_upcoming(
    status_data: Dict[str, Any],
    manual_override: Optional[Dict[str, Any]],
    now: datetime,
) -> Dict[str, Any]:
    scheduled = status_data.get("scheduled_reset")
    unannounced = status_data.get("unannounced_reset")
    active_watch = status_data.get("active_watch")
    latest = status_data.get("latest_reset") or {}
    forecast = status_data.get("forecast") or {}

    secondary_watch = build_secondary_watch(active_watch, now)
    forecast_pct = round(float(forecast.get("claim") or 0) * 100) if forecast.get("claim") is not None else None
    next_window = "2027-01-01 元旦假期 / 下一次重要模型或 Codex 客户端发版"

    # Priority 0: Maintainer manual GitHub Issue override
    if manual_override:
        return {
            "status": "manual",
            "pinned": True,
            "pinTone": "urgent",
            "sourceTier": "official",
            "sourceTierLabel": "维护者同步官方公告",
            "badge": "📌 维护者置顶 · 官方重置预告",
            "pinHeadline": manual_override["title"],
            "title": manual_override["title"],
            "detail": manual_override["detail"],
            "quote": None,
            "author": f"@{REPO_OWNER}",
            "announcedAt": manual_override.get("updatedAt"),
            "startsAt": manual_override.get("startsAt"),
            "startsAtCst": manual_override.get("startsAtCst") or "",
            "expiresAt": None,
            "sourceUrl": manual_override.get("sourceUrl") or manual_override.get("issueUrl"),
            "secondarySignal": secondary_watch,
            "nextWatchWindow": next_window,
        }

    # Priority 1: Official scheduled upcoming reset (strict auto-expiry: max 2h past scheduled_for!)
    if scheduled:
        sched_dt = parse_iso(scheduled.get("scheduled_for"))
        # Auto-expire stale scheduled resets once >2 hours past their deadline
        is_not_expired = sched_dt is None or (now <= sched_dt + timedelta(hours=2))
        sched_status = str(scheduled.get("status") or "pending").lower()
        is_active_sched = is_not_expired and (
            sched_status in ("pending", "awaiting_confirmation")
            or (sched_dt is not None and sched_dt > now)
        )
        if is_active_sched:
            cst_full = fmt_cst(sched_dt) if sched_dt else "即将落地"
            cst_short = fmt_cst(sched_dt, short=True) if sched_dt else "即将落地"
            rtype_cn = "储备重置卡" if str(scheduled.get("reset_type") or "").lower() == "banked" else "全局额度重置"
            author = "@" + str(scheduled.get("author") or "thsottiaux")
            quote = str(scheduled.get("text") or "").strip()
            awaiting = sched_dt is not None and sched_dt <= now
            expires_at = fmt_iso_z(sched_dt + timedelta(hours=2)) if sched_dt else None
            badge = (
                "🚨 官方确认 · 预告窗口已到（待确认）"
                if awaiting
                else "🚨 官方确认提前预告 · 自动置顶倒计时"
            )
            pin_headline = (
                f"Tibo 预告{rtype_cn}已进入落地窗口（预计 {cst_short}）"
                if awaiting
                else f"Tibo 官方提前预告：{rtype_cn}最迟 {cst_short}落地"
            )
            title = f"Tibo（{author}）官方预告下一轮 Codex {rtype_cn}：最迟 {cst_full}落地"
            detail = (
                f"已采集到 {author} 公开原帖定档窗口（最迟 {cst_full}）。"
                "建议重置落地前先放心用完当前 5h/周剩余配额，不必急着加购点数；窗口到期后 2 小时若未确认将自动撤下本置顶。"
            )
            return {
                "status": "scheduled",
                "pinned": True,
                "pinTone": "urgent",
                "sourceTier": "official",
                "sourceTierLabel": "官方确认",
                "badge": badge,
                "pinHeadline": pin_headline,
                "title": title,
                "detail": detail,
                "quote": quote[:260],
                "author": author,
                "announcedAt": fmt_iso_z(parse_iso(scheduled.get("observed_at"))),
                "startsAt": fmt_iso_z(sched_dt),
                "startsAtCst": cst_full,
                "expiresAt": expires_at,
                "sourceUrl": str(scheduled.get("tweet_url") or "https://x.com/thsottiaux"),
                "secondarySignal": secondary_watch,
                "nextWatchWindow": f"最迟 {cst_short}（到期自动撤下）",
            }

    # Priority 2: Detected unannounced global reset in progress (auto-expire after 12h)
    if unannounced:
        un_dt = parse_iso(unannounced.get("announced_at") or unannounced.get("observed_at"))
        if not un_dt or (now - un_dt) <= timedelta(hours=12):
            cst_short = fmt_cst(un_dt, short=True) if un_dt else "刚刚"
            return {
                "status": "unannounced",
                "pinned": True,
                "pinTone": "live",
                "sourceTier": "observed",
                "sourceTierLabel": "社区实测（未官宣）",
                "badge": "👁 社区实测 · 检测到未官宣额度重置",
                "pinHeadline": f"社区监测到 Codex 额度出现未官宣重置（{cst_short}）",
                "title": f"社区监测到未官宣 Codex 额度重置（{cst_short}）",
                "detail": str(unannounced.get("text") or "多位用户实测周额度自动归零恢复，但官方暂未发帖确认；建议先在 Codex 输入 /usage 自查。")[:260],
                "quote": str(unannounced.get("text") or "")[:240] or None,
                "author": "社区实测监测",
                "announcedAt": fmt_iso_z(un_dt),
                "startsAt": None,
                "startsAtCst": "",
                "expiresAt": fmt_iso_z(un_dt + timedelta(hours=12)) if un_dt else None,
                "sourceUrl": str(unannounced.get("permalink") or "https://gpt-resets.com/"),
                "secondarySignal": secondary_watch,
                "nextWatchWindow": next_window,
            }

    # Priority 3: Active watch signal from Tibo / watched accounts (already checked expires_at > now)
    if secondary_watch:
        level_cn = secondary_watch["levelLabel"]
        return {
            "status": "watch",
            "pinned": True,
            "pinTone": "warn",
            "sourceTier": "observed",
            "sourceTierLabel": "社区监测信号（非定档）",
            "badge": f"⚡ 社区信号（{level_cn}）· 尚未官宣具体时间",
            "pinHeadline": f"监测到 {secondary_watch['author']} 释放{level_cn}（尚未定档具体时间）",
            "title": f"监测到 {secondary_watch['author']} 释放重置{level_cn}（非官方定时承诺）",
            "detail": "自动监测到官方核心账号公开发言暗示后续可能触发重置，但目前尚未官宣确切落地时间；到期后将自动撤下。",
            "quote": secondary_watch["text"],
            "author": secondary_watch["author"],
            "announcedAt": fmt_iso_z(parse_iso(active_watch.get("observed_at"))),
            "startsAt": None,
            "startsAtCst": "",
            "expiresAt": secondary_watch["expiresAt"],
            "sourceUrl": secondary_watch["tweetUrl"],
            "secondarySignal": secondary_watch,
            "nextWatchWindow": f"观察期至 {secondary_watch['expiresAtCst'] or '未来 72 小时'}",
        }

    # Priority 4: Confirmed reset landed within past 24 hours
    latest_dt = parse_iso(latest.get("announced_at"))
    if latest_dt and (now - latest_dt) <= timedelta(hours=24):
        cst_short = fmt_cst(latest_dt, short=True)
        src = latest.get("source") or {}
        author = "@" + str(src.get("author") or "thsottiaux")
        return {
            "status": "just_reset",
            "pinned": True,
            "pinTone": "live",
            "sourceTier": "official",
            "sourceTierLabel": "官方确认",
            "badge": "✅ 官方确认 · 24 小时内刚刚触发重置",
            "pinHeadline": f"Tibo 已于 {cst_short}触发 Codex 全局重置，速查账号回满",
            "title": f"Tibo（{author}）已于 {fmt_cst(latest_dt)}触发 Codex 全局重置",
            "detail": "本轮官方重置刚刚生效不久，建议立刻打开 Codex CLI 输入 /usage 核对 5h/周额度是否已恢复至 100%。",
            "quote": str(latest.get("text") or "")[:240] or None,
            "author": author,
            "announcedAt": fmt_iso_z(latest_dt),
            "startsAt": None,
            "startsAtCst": "",
            "expiresAt": fmt_iso_z(latest_dt + timedelta(hours=24)),
            "sourceUrl": str(src.get("url") or "https://x.com/thsottiaux"),
            "secondarySignal": None,
            "nextWatchWindow": next_window,
        }

    # Priority 5: Quiet watching mode (unpinned)
    last_date_str = latest_dt.astimezone(CST).strftime("%Y-%m-%d") if latest_dt else "近期"
    prob_hint = f"（第三方历史模型估算未来 7 天概率约 {forecast_pct}%，仅供参考非官方承诺）" if forecast_pct is not None else ""
    return {
        "status": "watching",
        "pinned": False,
        "pinTone": "calm",
        "sourceTier": "forecast",
        "sourceTierLabel": "常规观察期",
        "badge": "👀 常规观察期 · 当前无未落地官方预告",
        "pinHeadline": "当前无待落地官方重置预告",
        "title": f"最近一次 Tibo 官方重置落地于 {last_date_str}；当前无未到期提前预告",
        "detail": (
            f"当前暂无尚未落地的官方定档预告{prob_hint}。当监测到新的官方预告、社区未官宣重置或强信号时，"
            "顶部将自动弹出对应分级的置顶提示，并在过期后自动撤下。"
        ),
        "quote": str(latest.get("text") or "")[:220] or None,
        "author": "@thsottiaux",
        "announcedAt": fmt_iso_z(latest_dt),
        "startsAt": None,
        "startsAtCst": "",
        "expiresAt": None,
        "sourceUrl": str((latest.get("source") or {}).get("url") or "https://x.com/thsottiaux"),
        "secondarySignal": None,
        "nextWatchWindow": next_window,
    }


def render_ssr_snippet(payload: Dict[str, Any]) -> str:
    """Render clean static HTML snapshot for docs/tibo-reset/index.html so crawlers see fresh text without JS."""
    up = payload.get("upcoming") or {}
    evs = (payload.get("events") or [])[:5]
    esc = html_lib.escape
    tier_label = esc(str(up.get("sourceTierLabel") or "官方动态"))
    title = esc(str(up.get("title") or ""))
    detail = esc(str(up.get("detail") or ""))
    quote = str(up.get("quote") or "").strip()
    src_url = esc(str(up.get("sourceUrl") or "https://x.com/thsottiaux"))
    upd = esc(fmt_cst(parse_iso(payload.get("updatedAt")), short=True) or str(payload.get("updatedAt") or ""))

    quote_html = (
        f'<p class="tibo-quote"><strong>{esc(str(up.get("author") or "@thsottiaux"))} 原文：</strong>“{esc(quote)}” '
        f'<a href="{src_url}" target="_blank" rel="noopener noreferrer">查看原帖 ↗</a></p>'
        if quote else ""
    )
    ev_rows = []
    for e in evs:
        ev_rows.append(
            f'<li><code>{esc(str(e.get("date") or ""))}</code> '
            f'[{esc(str(e.get("sourceTierLabel") or ""))} · {esc(str(e.get("typeLabel") or ""))}] '
            f'<strong>{esc(str(e.get("title") or ""))}</strong> — '
            f'<a href="{esc(str(e.get("sourceUrl") or "https://x.com/thsottiaux"))}" target="_blank" rel="noopener noreferrer">{esc(str(e.get("sourceLabel") or "来源"))}</a></li>'
        )
    return (
        f"{SSR_START}\n"
        f'<div class="ssr-snapshot" data-ssr-updated="{esc(str(payload.get("updatedAt") or ""))}">\n'
        f'  <div class="tibo-banner-top"><span class="badge warn">{tier_label}</span>'
        f'<span class="muted" style="font-size:0.78rem;">静态快照更新：{upd}</span></div>\n'
        f'  <h3>{title}</h3>\n'
        f'  <p class="muted" style="margin:0;font-size:0.88rem;">{detail}</p>\n'
        f'  {quote_html}\n'
        f'  <ul class="ssr-recent-list" style="margin:10px 0 0;padding-left:18px;font-size:0.84rem;color:#c9d1d9;">\n'
        f'    ' + "\n    ".join(ev_rows) + "\n"
        f'  </ul>\n'
        f'</div>\n'
        f"{SSR_END}"
    )


def update_tibo_ssr_and_sitemap(repo_root: Path, payload: Dict[str, Any], now: datetime) -> List[str]:
    touched: List[str] = []
    tibo_html = repo_root / "docs" / "tibo-reset" / "index.html"
    if tibo_html.exists():
        raw = tibo_html.read_text(encoding="utf-8")
        if SSR_START in raw and SSR_END in raw:
            i1 = raw.index(SSR_START)
            i2 = raw.index(SSR_END) + len(SSR_END)
            new_html = raw[:i1] + render_ssr_snippet(payload) + raw[i2:]
            if new_html != raw:
                tibo_html.write_text(new_html, encoding="utf-8", newline="\n")
                touched.append("docs/tibo-reset/index.html")

    # Update ONLY /tibo-reset/'s <lastmod> in sitemap.xml when substantive Tibo content changed
    sm_path = repo_root / "docs" / "sitemap.xml"
    if sm_path.exists():
        sm_raw = sm_path.read_text(encoding="utf-8")
        today_str = now.astimezone(CST).strftime("%Y-%m-%d")
        pat = re.compile(
            r"(<loc>https://betterzhu6-glitch\.github\.io/codex-cli-setup-and-billing-guide-zh/tibo-reset/</loc>\s*<lastmod>)([^<]+)(</lastmod>)"
        )
        new_sm = pat.sub(rf"\g<1>{today_str}\g<3>", sm_raw)
        if new_sm != sm_raw:
            sm_path.write_text(new_sm, encoding="utf-8", newline="\n")
            touched.append("docs/sitemap.xml")
    return touched


def strip_volatile(doc: Dict[str, Any]) -> Dict[str, Any]:
    clone = json.loads(json.dumps(doc, ensure_ascii=False))
    clone.pop("updatedAt", None)
    clone.pop("checkedAt", None)
    if isinstance(clone.get("forecast"), dict):
        clone["forecast"].pop("by", None)
        p = clone["forecast"].get("probabilityPct")
        if isinstance(p, (int, float)):
            clone["forecast"]["probabilityPct"] = int(round(p / 5.0) * 5)
    if isinstance(clone.get("stats"), dict):
        clone["stats"].pop("daysSinceLast", None)
    return clone


def write_github_output(kv: Dict[str, str]) -> None:
    out_path = os.environ.get("GITHUB_OUTPUT")
    if not out_path:
        return
    with open(out_path, "a", encoding="utf-8") as f:
        for k, v in kv.items():
            safe_v = str(v).replace("\r", " ").replace("\n", " ")
            f.write(f"{k}={safe_v}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description="Auto-sync Tibo Codex reset feeds into docs/tibo-resets.json")
    parser.add_argument(
        "--output",
        default=str(Path(__file__).resolve().parent.parent / "docs" / "tibo-resets.json"),
        help="Path to docs/tibo-resets.json",
    )
    parser.add_argument("--force", action="store_true", help="Always write output even when unchanged")
    args = parser.parse_args()

    out_path = Path(args.output)
    repo_root = out_path.resolve().parent.parent
    now = datetime.now(UTC)

    try:
        status_resp = http_get_json(GPT_RESETS_STATUS_URL, timeout=15)
        status_data = status_resp.get("data") or {}
        meta = status_resp.get("meta") or {}
    except Exception as exc:
        print(f"[ERROR] Failed to fetch {GPT_RESETS_STATUS_URL}: {exc}", file=sys.stderr)
        write_github_output({"changed": "false", "error": str(exc)})
        return 1

    raw_resets: List[Dict[str, Any]] = []
    try:
        resets_resp = http_get_json(GPT_RESETS_DATA_URL, timeout=15)
        if isinstance(resets_resp.get("data"), list):
            raw_resets = resets_resp["data"]
    except Exception as exc:
        print(f"[WARN] Failed to fetch {GPT_RESETS_DATA_URL}: {exc}", file=sys.stderr)

    openai_status = fetch_openai_status()
    news_items = fetch_chinese_news(limit=5)
    manual_override = fetch_maintainer_override(now)

    existing: Dict[str, Any] = {}
    if out_path.exists():
        try:
            existing = json.loads(out_path.read_text(encoding="utf-8"))
        except Exception:
            existing = {}

    events = build_events(raw_resets, limit=16) if raw_resets else existing.get("events", [])
    if not news_items and existing.get("news"):
        news_items = existing["news"]

    upcoming = compute_upcoming(status_data, manual_override, now)
    raw_stats = status_data.get("stats") or {}
    raw_forecast = status_data.get("forecast") or {}
    raw_attr = meta.get("attribution") or {}

    avg_days = raw_stats.get("avg_interval_days")
    avg_str = f"约 {avg_days} 天（累计 {raw_stats.get('total', 84)} 次）" if avg_days else "约 5–6 天（历史均值）"

    payload: Dict[str, Any] = {
        "schemaVersion": 3,
        "updatedAt": fmt_iso_z(now),
        "checkedAt": str(status_data.get("checked_at") or fmt_iso_z(now)),
        "autoSync": {
            "enabled": True,
            "cadence": "GitHub Actions 每 30 分钟巡检（仅实质变化时更新）+ 前端打开实时直连校对",
            "workflow": f"https://github.com/{REPO_SLUG}/actions/workflows/sync-tibo-resets.yml",
        },
        "attribution": {
            "text": str(raw_attr.get("text") or "Data from GPT Resets"),
            "url": str(raw_attr.get("url") or "https://gpt-resets.com/"),
            "license": str(raw_attr.get("license") or "CC BY 4.0"),
            "licenseUrl": str(raw_attr.get("license_url") or "https://creativecommons.org/licenses/by/4.0/"),
        },
        "maintainer": REPO_OWNER,
        "maintainerNote": (
            "本数据严格区分「官方确认 / 社区实测 / 统计预测」三类来源，预告过期后自动撤下；"
            "基础结构化重置数据来自 GPT Resets（CC BY 4.0），结合 OpenAI 官方状态页与中文科技资讯。"
        ),
        "officialSources": {
            "tiboX": "https://x.com/thsottiaux",
            "gptResets": "https://gpt-resets.com/",
            "openaiUsage": "https://chatgpt.com/#settings/Usage",
            "openaiStatus": "https://status.openai.com/",
            "submitIssue": SUBMIT_ISSUE_URL,
        },
        "upcoming": upcoming,
        "scheduledReset": status_data.get("scheduled_reset"),
        "activeWatch": build_secondary_watch(status_data.get("active_watch"), now),
        "forecast": {
            "sourceTier": "forecast",
            "disclaimer": "第三方历史间隔统计估算，仅供参考，不构成 OpenAI 官方承诺",
            "probabilityPct": round(float(raw_forecast["claim"]) * 100)
            if raw_forecast.get("claim") is not None
            else None,
            "days": raw_forecast.get("days", 7),
            "by": raw_forecast.get("by"),
        },
        "openaiStatus": openai_status,
        "stats": {
            "totalRecorded": raw_stats.get("total", len(events)),
            "lastGlobalResetDate": raw_stats.get("last_reset_at") or (status_data.get("latest_reset") or {}).get("announced_at"),
            "daysSinceLast": raw_stats.get("days_since_last"),
            "avgIntervalDays": avg_str,
            "longestWaitDays": raw_stats.get("longest_wait_days"),
            "cooldownNote": "常规冷却 48–72 小时，但假期与重大发版期间可能连续多日触发",
        },
        "manualOverride": manual_override,
        "events": events,
        "news": news_items,
    }

    # Substantive change check ONLY (do not touch sitemap/commits mechanically!)
    substantive_changed = args.force or not existing or (strip_volatile(payload) != strip_volatile(existing))

    touched: List[str] = []
    if substantive_changed:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
            newline="\n",
        )
        touched.append("docs/tibo-resets.json")
        touched.extend(update_tibo_ssr_and_sitemap(repo_root, payload, now))
        print(
            f"[UPDATED] {', '.join(touched)} | status={upcoming['status']} | tier={upcoming['sourceTier']} | "
            f"pinned={upcoming['pinned']} | events={len(events)} | news={len(news_items)}"
        )
    else:
        print(
            f"[UNCHANGED] {out_path} | status={upcoming['status']} | pinned={upcoming['pinned']}"
        )

    write_github_output(
        {
            "changed": "true" if substantive_changed else "false",
            "pinned": "true" if upcoming.get("pinned") else "false",
            "pin_status": str(upcoming.get("status") or "watching"),
            "pin_headline": str(upcoming.get("pinHeadline") or ""),
        }
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
