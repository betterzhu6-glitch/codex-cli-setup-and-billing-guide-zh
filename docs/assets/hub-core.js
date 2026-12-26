(function (global) {
  "use strict";

  var UTM_BASE = "utm_source=github&utm_medium=gh_pages&utm_campaign=codex-cli-guide";
  var FEED_URL = "https://goodshopit.online/codex-prices.json";
  var GPT_RESETS_LIVE_API = "https://gpt-resets.com/api/v1/status";
  var OPENAI_STATUS_URL = "https://status.openai.com/api/v2/status.json";
  var PRICE_HIST_KEY = "codex_price_snap_v2";
  var PRICE_REFRESH_SEC = 60;
  var PRICE_STALE_SEC = 900; // 15 minutes: beyond this, remove green "现货" badge

  var FALLBACK_ITEMS = [
    { slug: "goodshop-gpt-plus-direct", key: "plus", group: "subscription", name: "ChatGPT Plus 本人账号直充｜月付订阅", price: 119, officialUsd: 20, credits: null, unitPer100: null, inStock: true, note: "日常主力开发 + 网页聊天，免交密码", url: "https://goodshopit.online/products/goodshop-gpt-plus-direct" },
    { slug: "goodshop-gpt-go-direct", key: "go_direct", group: "subscription", name: "ChatGPT Go｜本人账号月付直充", price: 42, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "轻量月付入门档", url: "https://goodshopit.online/products/goodshop-gpt-go-direct" },
    { slug: "goodshop-gpt-go-eg-direct", key: "go_eg", group: "subscription", name: "ChatGPT Go 埃及区｜本人账号月付直充", price: 33, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "埃及区轻量月付档", url: "https://goodshopit.online/products/goodshop-gpt-go-eg-direct" },
    { slug: "goodshop-gpt-pro-5x-direct", key: "pro5x", group: "subscription", name: "ChatGPT Pro 5x｜本人账号月付直充", price: 702, officialUsd: 200, credits: null, unitPer100: null, inStock: true, note: "重度全天候多任务 Agent", url: "https://goodshopit.online/products/goodshop-gpt-pro-5x-direct" },
    { slug: "goodshop-gpt-pro-5x-eg-direct", key: "pro5x_eg", group: "subscription", name: "ChatGPT Pro 5x 埃及区｜本人账号月付直充", price: 679, officialUsd: 200, credits: null, unitPer100: null, inStock: true, note: "埃及区 Pro 5x 直充", url: "https://goodshopit.online/products/goodshop-gpt-pro-5x-eg-direct" },
    { slug: "goodshop-gpt-pro-5x-cl-direct", key: "pro5x_cl", group: "subscription", name: "ChatGPT Pro 5x 智利区｜本人账号月付直充", price: 649, officialUsd: 200, credits: null, unitPer100: null, inStock: true, note: "智利区 Pro 5x 直充", url: "https://goodshopit.online/products/goodshop-gpt-pro-5x-cl-direct" },
    { slug: "goodshop-gpt-pro-20x-direct", key: "pro20x", group: "subscription", name: "ChatGPT Pro 20x｜本人账号月付直充", price: 1119, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "高倍率 Pro 20x 直充", url: "https://goodshopit.online/products/goodshop-gpt-pro-20x-direct" },
    { slug: "goodshop-gpt-pro-50x-direct", key: "pro50x", group: "subscription", name: "ChatGPT Pro 50x｜本人账号月付直充", price: 3500, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "超高倍率 Pro 50x 直充", url: "https://goodshopit.online/products/goodshop-gpt-pro-50x-direct" },
    { slug: "goodshop-gpt-pro-50x-eg-direct", key: "pro50x_eg", group: "subscription", name: "ChatGPT Pro 50x 埃及区｜本人账号月付直充", price: 3380, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "埃及区 Pro 50x 直充", url: "https://goodshopit.online/products/goodshop-gpt-pro-50x-eg-direct" },
    { slug: "goodshop-gpt-credit250-direct", key: "credit250", group: "credits", name: "Codex 点数 250｜本人账号加购", price: 73, officialUsd: null, credits: 250, unitPer100: 29.2, inStock: true, note: "Plus/Pro 周期额度小额补量", url: "https://goodshopit.online/products/goodshop-gpt-credit250-direct" },
    { slug: "goodshop-gpt-credit500-direct", key: "credit500", group: "credits", name: "Codex 点数 500｜本人账号加购", price: 142, officialUsd: null, credits: 500, unitPer100: 28.4, inStock: true, note: "中度项目冲刺周期补量", url: "https://goodshopit.online/products/goodshop-gpt-credit500-direct" },
    { slug: "goodshop-gpt-credit1000-direct", key: "credit1000", group: "credits", name: "Codex 点数 1000｜本人账号加购", price: 275, officialUsd: null, credits: 1000, unitPer100: 27.5, inStock: true, note: "单价更优的千点高频补量档", url: "https://goodshopit.online/products/goodshop-gpt-credit1000-direct" },
    { slug: "goodshop-gpt-credit2500-direct", key: "credit2500", group: "credits", name: "Codex 点数 2500｜本人账号加购", price: 699, officialUsd: null, credits: 2500, unitPer100: 27.96, inStock: true, note: "大额补量档（下单前可对比多单组合成本）", url: "https://goodshopit.online/products/goodshop-gpt-credit2500-direct" },
    { slug: "goodshop-gpt-credit5000-direct", key: "credit5000", group: "credits", name: "Codex 点数 5000｜本人账号加购", price: 1349, officialUsd: null, credits: 5000, unitPer100: 26.98, inStock: true, note: "每百点单价最低的主力大额档", url: "https://goodshopit.online/products/goodshop-gpt-credit5000-direct" },
    { slug: "goodshop-gpt-credit25000-direct", key: "credit25000", group: "credits", name: "Codex 点数 25000｜本人账号加购", price: 6800, officialUsd: null, credits: 25000, unitPer100: 27.2, inStock: true, note: "团队/超重度 25000 点加购档", url: "https://goodshopit.online/products/goodshop-gpt-credit25000-direct" },
    { slug: "goodshop-prodseller-codex10m", key: "api10m_mirai", group: "api", name: "Codex API（MiraiAPI）｜1000 万 Token · 1 天", price: 8.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "轻度尝鲜 / 跑脚本 / 跳过客户端验证", url: "https://goodshopit.online/products/goodshop-prodseller-codex10m" },
    { slug: "goodshop-prodseller-codex50m", key: "api50m", group: "api", name: "Codex API（MiraiAPI）｜5000 万 Token · 2 天", price: 21.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "两天大流量脚本冲刺", url: "https://goodshopit.online/products/goodshop-prodseller-codex50m" },
    { slug: "goodshop-prodseller-codex100m", key: "api100m_mirai", group: "api", name: "Codex API（MiraiAPI）｜1 亿 Token · 3 天", price: 39.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "三天大流量 1 亿 Token 冲刺包", url: "https://goodshopit.online/products/goodshop-prodseller-codex100m" },
    { slug: "goodshop-prodseller-codex10m-zxapi", key: "api10m_zx", group: "api", name: "Codex API（ZxAPI）｜1000 万 Credits · 1 天", price: 11.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "双通道备选 10M 体验包", url: "https://goodshopit.online/products/goodshop-prodseller-codex10m-zxapi" },
    { slug: "goodshop-prodseller-codex50m-zxapi", key: "api50m_zx", group: "api", name: "Codex API（ZxAPI）｜5000 万 Credits · 1 天", price: 34.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "双通道 50M 当日高并发包", url: "https://goodshopit.online/products/goodshop-prodseller-codex50m-zxapi" },
    { slug: "goodshop-prodseller-codex100m-zxapi", key: "api100m_zx", group: "api", name: "Codex API（ZxAPI）｜1 亿 Credits · 1 天", price: 49.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "双通道 1 亿 Credits 当日冲刺包", url: "https://goodshopit.online/products/goodshop-prodseller-codex100m-zxapi" },
    { slug: "codex-phone-once-channel-2", key: "sms_once", group: "sms", name: "Codex 手机验证｜单次接码 · 稳定主推", price: 3, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "首次登录过 auth.openai.com/add-phone", url: "https://goodshopit.online/products/codex-phone-once-channel-2" },
    { slug: "goodshop-openai-pingme-30d", key: "sms_30d", group: "sms", name: "Codex/OpenAI 30 天接码｜共 2 条短信", price: 9.9, officialUsd: null, credits: null, unitPer100: null, inStock: true, note: "30 天换机或二次复验保号", url: "https://goodshopit.online/products/goodshop-openai-pingme-30d" }
  ];

  var FALLBACK_TIBO = {
    schemaVersion: 3,
    updatedAt: "2026-12-26T12:45:00Z",
    checkedAt: "2026-12-26T12:45:00Z",
    officialSources: {
      tiboX: "https://x.com/thsottiaux",
      gptResets: "https://gpt-resets.com/",
      submitIssue: "https://github.com/betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh/issues/new?title=%5BTibo%E9%87%8D%E7%BD%AE%E9%A2%84%E5%91%8A%5D%20"
    },
    upcoming: {
      status: "watching",
      pinned: false,
      pinTone: "calm",
      sourceTier: "forecast",
      sourceTierLabel: "常规观察期",
      badge: "👀 正在同步最新 Tibo 官方状态…",
      pinHeadline: "正在同步最新 Tibo 重置状态",
      title: "正在加载最新 Tibo（@thsottiaux）官方重置与提前预告数据…",
      detail: "系统严格区分「官方确认」「社区实测」与「统计预测」，过期预告会自动撤下。",
      startsAt: null,
      sourceUrl: "https://x.com/thsottiaux"
    },
    forecast: { sourceTier: "forecast", probabilityPct: null, days: 7, disclaimer: "第三方历史间隔统计估算，仅供参考，不构成 OpenAI 官方承诺" },
    stats: { totalRecorded: 84, lastGlobalResetDate: "2026-12-25T22:49:48Z", avgIntervalDays: "约 5.6 天（累计 84 次）" },
    events: [],
    news: []
  };

  function pad2(n) { return n < 10 ? "0" + n : String(n); }
  function escHtml(s) {
    return String(s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }
  function fmtYuan(n) {
    if (n === null || n === undefined || isNaN(n)) return "见商品页";
    var v = Number(n);
    return "¥" + (Math.round(v * 100) % 100 === 0 ? String(Math.round(v)) : v.toFixed(2).replace(/0$/, "").replace(/\.0$/, ""));
  }
  function fmtCstIso(isoStr, shortFmt) {
    if (!isoStr) return "";
    var ms = new Date(isoStr).getTime();
    if (isNaN(ms)) return "";
    var d = new Date(ms + 8 * 3600000);
    var y = d.getUTCFullYear();
    var mo = pad2(d.getUTCMonth() + 1);
    var da = pad2(d.getUTCDate());
    var h = pad2(d.getUTCHours());
    var mi = pad2(d.getUTCMinutes());
    return (shortFmt ? (mo + "-" + da + " " + h + ":" + mi) : (y + "-" + mo + "-" + da + " " + h + ":" + mi)) + "（北京时间）";
  }
  function fmtCountdownHMS(targetIso) {
    if (!targetIso) return null;
    var diff = Math.floor((new Date(targetIso).getTime() - Date.now()) / 1000);
    if (isNaN(diff)) return null;
    if (diff <= 0) return { done: true, diffSec: diff, text: "已到预计窗口 · 待官方确认" };
    var d = Math.floor(diff / 86400);
    var h = Math.floor((diff % 86400) / 3600);
    var m = Math.floor((diff % 3600) / 60);
    var s = diff % 60;
    var hms = pad2(h) + ":" + pad2(m) + ":" + pad2(s);
    return { done: false, diffSec: diff, text: (d > 0 ? (d + "天 " + hms) : hms) };
  }
  function utmLink(base, content) {
    return base + (base.indexOf("?") === -1 ? "?" : "&") + UTM_BASE + "&utm_content=" + encodeURIComponent(content || "hub");
  }

  /* ===== TIBO AUTO-EXPIRY & EPISTEMIC TIER MERGE ===== */
  function buildLiveSecondaryWatch(aw) {
    if (!aw) return null;
    if (aw.expires_at && new Date(aw.expires_at).getTime() <= Date.now()) return null;
    var lv = String(aw.level || "elevated").toLowerCase();
    var hints = Array.isArray(aw.episode_hints) ? aw.episode_hints.slice(-3).map(function (h) {
      return {
        text: String(h.text || "").slice(0, 200),
        url: h.tweet_url || "https://x.com/thsottiaux",
        author: "@" + (h.author || "thsottiaux"),
        observedAtCst: fmtCstIso(h.observed_at, true)
      };
    }) : [];
    return {
      level: lv,
      levelLabel: lv === "strong" ? "强烈信号" : "升温预警",
      sourceTier: "observed",
      sourceTierLabel: "社区监测信号（非官方定档）",
      text: String(aw.text || "").slice(0, 220),
      tweetUrl: aw.tweet_url || "https://x.com/thsottiaux",
      author: "@" + (aw.author || "thsottiaux"),
      expiresAt: aw.expires_at || null,
      expiresAtCst: fmtCstIso(aw.expires_at, true),
      hints: hints
    };
  }

  function applyExpiryGuard(doc) {
    if (!doc || !doc.upcoming) return doc;
    var u = doc.upcoming;
    var nowMs = Date.now();
    // Auto-expire past pins cleanly so outdated announcements never linger
    if (u.pinned && u.expiresAt && new Date(u.expiresAt).getTime() <= nowMs) {
      doc.upcoming = {
        status: "watching",
        pinned: false,
        pinTone: "calm",
        sourceTier: "forecast",
        sourceTierLabel: "常规观察期",
        badge: "👀 原预告窗口已过期 · 自动撤下置顶",
        pinHeadline: "当前无未到期官方重置预告",
        title: "上一条重置预告窗口已过期，当前转入常规观察期",
        detail: "系统已自动撤下过期的置顶提示；点击「实时刷新」可立刻向最新状态源复核。",
        startsAt: null,
        expiresAt: null,
        sourceUrl: "https://x.com/thsottiaux",
        secondarySignal: null
      };
    }
    return doc;
  }

  function mergeLiveGptResetsStatus(base, liveResp) {
    if (!liveResp || !liveResp.data) return applyExpiryGuard(base);
    var d = liveResp.data;
    var next = JSON.parse(JSON.stringify(base || FALLBACK_TIBO));
    next.checkedAt = d.checked_at || (liveResp.meta && liveResp.meta.generated_at) || new Date().toISOString();

    if (d.stats) {
      next.stats = next.stats || {};
      if (d.stats.total) next.stats.totalRecorded = d.stats.total;
      if (d.stats.last_reset_at) next.stats.lastGlobalResetDate = d.stats.last_reset_at;
      if (d.stats.avg_interval_days) {
        next.stats.avgIntervalDays = "约 " + d.stats.avg_interval_days + " 天（累计 " + (d.stats.total || 84) + " 次）";
      }
    }
    if (d.forecast && d.forecast.claim !== undefined && d.forecast.claim !== null) {
      next.forecast = {
        sourceTier: "forecast",
        disclaimer: "第三方历史间隔统计估算，仅供参考，不构成 OpenAI 官方承诺",
        probabilityPct: Math.round(Number(d.forecast.claim) * 100),
        days: d.forecast.days || 7,
        by: d.forecast.by || null
      };
    }
    if (next.manualOverride && next.upcoming && next.upcoming.status === "manual") {
      next.upcoming.secondarySignal = buildLiveSecondaryWatch(d.active_watch);
      return applyExpiryGuard(next);
    }

    var nowMs = Date.now();
    var secWatch = buildLiveSecondaryWatch(d.active_watch);
    var sched = d.scheduled_reset;
    var unann = d.unannounced_reset;
    var latest = d.latest_reset || {};

    var schedMs = sched && sched.scheduled_for ? new Date(sched.scheduled_for).getTime() : NaN;
    var schedNotExpired = isNaN(schedMs) || nowMs <= (schedMs + 2 * 3600000);
    if (sched && schedNotExpired && (sched.status === "pending" || sched.status === "awaiting_confirmation" || (!isNaN(schedMs) && schedMs > nowMs))) {
      var cstFull = fmtCstIso(sched.scheduled_for, false) || "即将落地";
      var cstShort = fmtCstIso(sched.scheduled_for, true) || "即将落地";
      var rtypeCn = String(sched.reset_type || "").toLowerCase() === "banked" ? "储备重置卡" : "全局额度重置";
      var author = "@" + (sched.author || "thsottiaux");
      var awaiting = !isNaN(schedMs) && schedMs <= nowMs;
      next.upcoming = {
        status: "scheduled",
        pinned: true,
        pinTone: "urgent",
        sourceTier: "official",
        sourceTierLabel: "官方确认",
        badge: awaiting ? "🚨 官方确认 · 预告窗口已到（待确认）" : "🚨 官方确认提前预告 · 自动置顶倒计时",
        pinHeadline: awaiting ? ("Tibo 预告" + rtypeCn + "已进入落地窗口（预计 " + cstShort + "）") : ("Tibo 官方提前预告：" + rtypeCn + "最迟 " + cstShort + "落地"),
        title: "Tibo（" + author + "）官方预告下一轮 Codex " + rtypeCn + "：最迟 " + cstFull + "落地",
        detail: "已实时核对 " + author + " 公开原帖定档时间（最迟 " + cstFull + "）。建议先用完当前 5h/周剩余额度，不必急着加购点数；到期 2 小时未确认将自动撤下。",
        quote: String(sched.text || "").slice(0, 260),
        author: author,
        announcedAt: sched.observed_at || null,
        startsAt: sched.scheduled_for || null,
        startsAtCst: cstFull,
        expiresAt: !isNaN(schedMs) ? new Date(schedMs + 2 * 3600000).toISOString() : null,
        sourceUrl: sched.tweet_url || "https://x.com/thsottiaux",
        secondarySignal: secWatch
      };
    } else if (unann && (!unann.announced_at || (nowMs - new Date(unann.announced_at).getTime()) <= 12 * 3600000)) {
      var uShort = fmtCstIso(unann.announced_at || unann.observed_at, true) || "刚刚";
      next.upcoming = {
        status: "unannounced",
        pinned: true,
        pinTone: "live",
        sourceTier: "observed",
        sourceTierLabel: "社区实测（未官宣）",
        badge: "👁 社区实测 · 检测到未官宣额度重置",
        pinHeadline: "社区监测到 Codex 额度出现未官宣重置（" + uShort + "）",
        title: "社区监测到未官宣 Codex 额度重置（" + uShort + "）",
        detail: String(unann.text || "多位用户反馈周额度自动归零，官方暂未公告；建议直接运行 /usage 自查。").slice(0, 260),
        quote: String(unann.text || "").slice(0, 240) || null,
        author: "社区实测监测",
        announcedAt: unann.announced_at || null,
        startsAt: null,
        expiresAt: unann.announced_at ? new Date(new Date(unann.announced_at).getTime() + 12 * 3600000).toISOString() : null,
        sourceUrl: unann.permalink || "https://gpt-resets.com/",
        secondarySignal: secWatch
      };
    } else if (secWatch) {
      next.upcoming = {
        status: "watch",
        pinned: true,
        pinTone: "warn",
        sourceTier: "observed",
        sourceTierLabel: "社区监测信号（非定档）",
        badge: "⚡ 社区信号（" + secWatch.levelLabel + "）· 尚未官宣具体时间",
        pinHeadline: "监测到 " + secWatch.author + " 释放" + secWatch.levelLabel + "（尚未定档具体时间）",
        title: "监测到 " + secWatch.author + " 释放重置" + secWatch.levelLabel + "（非官方定时承诺）",
        detail: "核心账号近期公开发言暗示可能触发后续重置，但尚未官宣确切时间；到期后自动撤下。",
        quote: secWatch.text,
        author: secWatch.author,
        announcedAt: d.active_watch && d.active_watch.observed_at || null,
        startsAt: null,
        expiresAt: secWatch.expiresAt,
        sourceUrl: secWatch.tweetUrl,
        secondarySignal: secWatch
      };
    } else if (latest.announced_at && (nowMs - new Date(latest.announced_at).getTime()) <= 24 * 3600000) {
      var lShort = fmtCstIso(latest.announced_at, true);
      var lAuth = "@" + ((latest.source && latest.source.author) || "thsottiaux");
      next.upcoming = {
        status: "just_reset",
        pinned: true,
        pinTone: "live",
        sourceTier: "official",
        sourceTierLabel: "官方确认",
        badge: "✅ 官方确认 · 24 小时内刚刚触发重置",
        pinHeadline: "Tibo 已于 " + lShort + "触发 Codex 全局重置，速查账号回满",
        title: "Tibo（" + lAuth + "）已于 " + fmtCstIso(latest.announced_at, false) + "触发 Codex 全局重置",
        detail: "本轮官方重置刚刚落地，建议打开 Codex CLI 输入 /usage 核对额度恢复。",
        quote: String(latest.text || "").slice(0, 240) || null,
        author: lAuth,
        announcedAt: latest.announced_at,
        startsAt: null,
        expiresAt: new Date(new Date(latest.announced_at).getTime() + 24 * 3600000).toISOString(),
        sourceUrl: (latest.source && latest.source.url) || "https://x.com/thsottiaux",
        secondarySignal: null
      };
    } else {
      next.upcoming = {
        status: "watching",
        pinned: false,
        pinTone: "calm",
        sourceTier: "forecast",
        sourceTierLabel: "常规观察期",
        badge: "👀 常规观察期 · 当前无未落地官方预告",
        pinHeadline: "当前无未到期官方重置预告",
        title: "最近一次 Tibo 官方重置落地于 " + String(latest.announced_at || "近期").slice(0, 10) + "；当前无未到期提前预告",
        detail: "暂无尚未落地的官方定档预告；一旦出现新的官方确认预告或社区未官宣信号，顶部将自动置顶并在过期后撤下。",
        quote: String(latest.text || "").slice(0, 220) || null,
        author: "@thsottiaux",
        announcedAt: latest.announced_at || null,
        startsAt: null,
        expiresAt: null,
        sourceUrl: (latest.source && latest.source.url) || "https://x.com/thsottiaux",
        secondarySignal: null
      };
    }
    return applyExpiryGuard(next);
  }

  /* ===== EXACT DP CREDITS OPTIMIZER & BUDGET RECOMMENDER ===== */
  function solveBestCredits(targetCredits, items) {
    var target = Math.max(250, Math.round(Number(targetCredits) || 0));
    var inStockTiers = (items || []).filter(function (it) {
      return it.group === "credits" && it.inStock && Number(it.credits) > 0 && Number(it.price) > 0;
    }).sort(function (a, b) { return a.credits - b.credits; });

    if (!inStockTiers.length) {
      return { ok: false, reason: "当前全部点数档位均暂售罄或暂无可用报价" };
    }
    // Step unit = 250 credits (GCD of 250, 500, 1000, 2500, 5000, 25000)
    var step = 250;
    var needUnits = Math.ceil(target / step);
    var maxTierUnits = Math.ceil(inStockTiers[inStockTiers.length - 1].credits / step);
    var limit = Math.min(needUnits + maxTierUnits, 400); // up to 100,000 credits

    var dp = new Array(limit + 1);
    var choice = new Array(limit + 1);
    dp[0] = 0;
    for (var u = 1; u <= limit; u++) dp[u] = Infinity;

    for (var i = 0; i < inStockTiers.length; i++) {
      var t = inStockTiers[i];
      var tu = Math.round(t.credits / step);
      var cost = Math.round(Number(t.price) * 100); // integer cents
      for (var cur = tu; cur <= limit; cur++) {
        if (dp[cur - tu] + cost < dp[cur]) {
          dp[cur] = dp[cur - tu] + cost;
          choice[cur] = i;
        }
      }
    }

    var bestU = -1;
    var bestCost = Infinity;
    for (var c = needUnits; c <= limit; c++) {
      if (dp[c] < bestCost) {
        bestCost = dp[c];
        bestU = c;
      }
    }
    if (bestU === -1 || !isFinite(bestCost)) {
      return { ok: false, reason: "超出单次测算范围（最高支持 100,000 点）" };
    }

    var counts = {};
    var trace = bestU;
    while (trace > 0 && choice[trace] !== undefined) {
      var idx = choice[trace];
      var tier = inStockTiers[idx];
      counts[tier.key] = (counts[tier.key] || 0) + 1;
      trace -= Math.round(tier.credits / step);
    }

    var combo = [];
    for (var j = inStockTiers.length - 1; j >= 0; j--) {
      var tj = inStockTiers[j];
      if (counts[tj.key]) {
        combo.push({ item: tj, qty: counts[tj.key], subtotal: Number((tj.price * counts[tj.key]).toFixed(2)) });
      }
    }
    var totalCredits = bestU * step;
    var totalPrice = Number((bestCost / 100).toFixed(2));
    var unitPer100 = Number(((totalPrice / totalCredits) * 100).toFixed(2));

    // Compare against exact single-pack SKU if one exists in stock
    var exactSingle = null;
    for (var k = 0; k < inStockTiers.length; k++) {
      if (inStockTiers[k].credits === target) {
        exactSingle = inStockTiers[k];
        break;
      }
    }
    var savingsVsSingle = exactSingle ? Number((exactSingle.price - totalPrice).toFixed(2)) : 0;

    return {
      ok: true,
      target: target,
      totalCredits: totalCredits,
      totalPrice: totalPrice,
      unitPer100: unitPer100,
      combo: combo,
      exactSingle: exactSingle,
      savingsVsSingle: savingsVsSingle
    };
  }

  function recommendByBudget(budgetCny, items) {
    var budget = Math.max(0, Number(budgetCny) || 0);
    var budgetCents = Math.round(budget * 100);
    var inStockAll = (items || []).filter(function (it) { return it.inStock && Number(it.price) > 0; });
    var inStockCredits = inStockAll.filter(function (it) { return it.group === "credits" && Number(it.credits) > 0; });

    // Unbounded knapsack for max credits within budget (exact cents up to ¥10,000 -> cap scale at 1 yuan steps if large)
    var bestCredits = 0;
    var creditsCombo = [];
    var creditsCost = 0;
    if (inStockCredits.length && budget >= 1) {
      var scale = budget > 5000 ? 100 : 10; // 0.1 CNY precision up to ¥5000, 1 CNY above
      var cap = Math.min(Math.floor(budgetCents / scale), 60000);
      var dp = new Int32Array(cap + 1);
      var pick = new Int16Array(cap + 1);
      pick.fill(-1);
      for (var i = 0; i < inStockCredits.length; i++) {
        var cItem = inStockCredits[i];
        var w = Math.ceil(Math.round(cItem.price * 100) / scale);
        var val = cItem.credits;
        if (w <= 0 || w > cap) continue;
        for (var b = w; b <= cap; b++) {
          if (dp[b - w] + val > dp[b]) {
            dp[b] = dp[b - w] + val;
            pick[b] = i;
          }
        }
      }
      // Find minimum spend that achieves maximum credits dp[cap]
      bestCredits = dp[cap];
      var minB = cap;
      while (minB > 0 && dp[minB - 1] === bestCredits) minB--;
      if (bestCredits > 0) {
        var counts = {};
        var cur = minB;
        while (cur > 0 && pick[cur] >= 0) {
          var ci = inStockCredits[pick[cur]];
          counts[ci.key] = (counts[ci.key] || 0) + 1;
          cur -= Math.ceil(Math.round(ci.price * 100) / scale);
        }
        inStockCredits.slice().sort(function (a, b) { return b.credits - a.credits; }).forEach(function (it) {
          if (counts[it.key]) {
            var sub = Number((it.price * counts[it.key]).toFixed(2));
            creditsCost = Number((creditsCost + sub).toFixed(2));
            creditsCombo.push({ item: it, qty: counts[it.key], subtotal: sub });
          }
        });
      }
    }

    var affordableSubs = inStockAll.filter(function (it) { return it.group === "subscription" && it.price <= budget; })
      .sort(function (a, b) { return b.price - a.price; });
    var affordableApi = inStockAll.filter(function (it) { return it.group === "api" && it.price <= budget; })
      .sort(function (a, b) { return b.price - a.price; });

    return {
      budget: budget,
      bestCredits: bestCredits,
      creditsCost: creditsCost,
      creditsLeftover: Number((budget - creditsCost).toFixed(2)),
      creditsCombo: creditsCombo,
      affordableSubs: affordableSubs.slice(0, 3),
      affordableApi: affordableApi.slice(0, 3)
    };
  }

  /* ===== PRICE ENGINE WITH TRUE 60s AUTO-REFRESH, STALENESS GUARD & LOCAL DIFF ===== */
  function loadPriceSnapshot() {
    try {
      if (typeof localStorage !== "undefined") {
        var raw = localStorage.getItem(PRICE_HIST_KEY);
        if (raw) return JSON.parse(raw);
      }
    } catch (e) {}
    return null;
  }

  function savePriceSnapshot(items, updatedAt) {
    try {
      if (typeof localStorage !== "undefined") {
        var prices = {};
        for (var i = 0; i < items.length; i++) prices[items[i].slug] = items[i].price;
        localStorage.setItem(PRICE_HIST_KEY, JSON.stringify({ updatedAt: updatedAt, savedAt: Date.now(), prices: prices }));
      }
    } catch (e) {}
  }

  function computePriceDeltas(prevSnap, items) {
    var deltas = {};
    if (!prevSnap || !prevSnap.prices) return deltas;
    for (var i = 0; i < items.length; i++) {
      var it = items[i];
      var oldP = prevSnap.prices[it.slug];
      if (typeof oldP === "number" && typeof it.price === "number" && Math.abs(it.price - oldP) >= 0.01) {
        deltas[it.slug] = { oldPrice: oldP, diff: Number((it.price - oldP).toFixed(2)), since: prevSnap.updatedAt || "" };
      }
    }
    return deltas;
  }

  function createPriceController(onUpdate) {
    var state = {
      items: FALLBACK_ITEMS.slice(),
      mode: "fallback", // "live" | "stale" | "fallback"
      isFresh: false,
      updatedAt: "",
      fetchedAtMs: 0,
      ageSec: Infinity,
      nextRefreshIn: PRICE_REFRESH_SEC,
      deltas: {}
    };
    var prevSnap = loadPriceSnapshot();
    var tickTimer = null;

    function recomputeFreshness() {
      if (state.mode === "fallback" || !state.updatedAt) {
        state.isFresh = false;
        state.ageSec = Infinity;
        return;
      }
      var ts = new Date(state.updatedAt).getTime();
      var age = isNaN(ts) ? Infinity : Math.max(0, Math.floor((Date.now() - ts) / 1000));
      state.ageSec = age;
      state.isFresh = age <= PRICE_STALE_SEC;
      state.mode = state.isFresh ? "live" : "stale";
    }

    function fetchNow(forceBypass) {
      if (typeof fetch !== "function") {
        recomputeFreshness();
        if (onUpdate) onUpdate(state);
        return Promise.resolve(state);
      }
      var ctrl = typeof AbortController === "function" ? new AbortController() : null;
      var tOut = ctrl ? setTimeout(function () { ctrl.abort(); }, 5000) : null;
      var url = FEED_URL + (forceBypass ? "?t=" + Date.now() : "");
      return fetch(url, ctrl ? { signal: ctrl.signal } : {})
        .then(function (r) { if (!r.ok) throw new Error("HTTP " + r.status); return r.json(); })
        .then(function (d) {
          if (tOut) clearTimeout(tOut);
          if (!d || !Array.isArray(d.items) || !d.items.length) throw new Error("empty");
          state.items = d.items;
          state.updatedAt = d.updatedAt || new Date().toISOString();
          state.fetchedAtMs = Date.now();
          state.mode = "live";
          state.nextRefreshIn = PRICE_REFRESH_SEC;
          state.deltas = computePriceDeltas(prevSnap, state.items);
          if (!prevSnap || Object.keys(state.deltas).length > 0) {
            savePriceSnapshot(state.items, state.updatedAt);
            prevSnap = loadPriceSnapshot();
          }
          recomputeFreshness();
          if (onUpdate) onUpdate(state);
          return state;
        })
        .catch(function () {
          if (tOut) clearTimeout(tOut);
          if (state.fetchedAtMs === 0) state.mode = "fallback";
          recomputeFreshness();
          state.nextRefreshIn = PRICE_REFRESH_SEC;
          if (onUpdate) onUpdate(state);
          return state;
        });
    }

    function start() {
      fetchNow(false);
      if (typeof setInterval === "function" && !tickTimer) {
        tickTimer = setInterval(function () {
          if (typeof document !== "undefined" && document.hidden) return;
          recomputeFreshness();
          state.nextRefreshIn -= 1;
          if (state.nextRefreshIn <= 0) {
            state.nextRefreshIn = PRICE_REFRESH_SEC;
            fetchNow(true);
          } else if (onUpdate) {
            onUpdate(state, true);
          }
        }, 1000);
      }
      if (typeof document !== "undefined" && document.addEventListener) {
        document.addEventListener("visibilitychange", function () {
          if (!document.hidden && (Date.now() - state.fetchedAtMs) >= PRICE_REFRESH_SEC * 1000) {
            fetchNow(true);
          }
        });
      }
    }

    return {
      state: state,
      fetchNow: fetchNow,
      start: start
    };
  }

  /* ===== GLOBAL TOP PIN BAR + SHARED TIBO LOADER ===== */
  function initGlobalTibo(options) {
    var opts = options || {};
    var rootPrefix = opts.rootPrefix || "./";
    var onData = opts.onData || function () {};
    var tiboState = { data: FALLBACK_TIBO, source: "fallback", dismissed: false };

    function renderPinBar() {
      var bar = document.getElementById("tibo-top-pin");
      if (!bar) return;
      var doc = applyExpiryGuard(tiboState.data);
      var up = (doc && doc.upcoming) || FALLBACK_TIBO.upcoming;
      if (!up.pinned || tiboState.dismissed) {
        bar.className = "top-pin-bar";
        return;
      }
      var tone = up.pinTone || (up.status === "scheduled" || up.status === "manual" ? "urgent" : (up.status === "watch" ? "warn" : "live"));
      bar.className = "top-pin-bar active tone-" + tone;
      var bEl = document.getElementById("tibo-top-badge");
      var tEl = document.getElementById("tibo-top-title");
      var sEl = document.getElementById("tibo-top-src");
      if (bEl) {
        var tierPrefix = up.sourceTier === "official" ? "✅ 官方确认" : (up.sourceTier === "observed" ? "👁 社区实测" : "📌 置顶");
        bEl.textContent = tierPrefix + (up.status === "scheduled" ? " · 提前预告" : (up.status === "watch" ? " · 强信号" : ""));
      }
      if (tEl) tEl.textContent = up.pinHeadline || up.title || "";
      if (sEl) sEl.href = up.sourceUrl || "https://x.com/thsottiaux";
      tickPinCountdown();
    }

    function tickPinCountdown() {
      var doc = applyExpiryGuard(tiboState.data);
      var up = (doc && doc.upcoming) || {};
      var cd = up.startsAt ? fmtCountdownHMS(up.startsAt) : null;
      var topCd = document.getElementById("tibo-top-countdown");
      if (topCd) {
        if (cd && up.pinned) {
          topCd.style.display = "inline-block";
          topCd.textContent = cd.done ? cd.text : ("距最迟落地 " + cd.text);
        } else {
          topCd.style.display = "none";
        }
      }
      var banCd = document.getElementById("tibo-banner-countdown");
      if (banCd && cd) {
        banCd.textContent = cd.done ? cd.text : ("⏱️ 距最迟落地还剩 " + cd.text);
      }
    }

    var dismissBtn = document.getElementById("tibo-top-dismiss");
    if (dismissBtn) {
      dismissBtn.addEventListener("click", function () {
        tiboState.dismissed = true;
        renderPinBar();
      });
    }

    function refresh(forceLive) {
      if (typeof fetch !== "function") {
        renderPinBar();
        onData(tiboState.data, "fallback");
        return Promise.resolve(tiboState.data);
      }
      var repoUrl = rootPrefix + "tibo-resets.json?t=" + (forceLive ? Date.now() : Math.floor(Date.now() / 60000));
      var liveUrl = GPT_RESETS_LIVE_API + (forceLive ? "?t=" + Date.now() : "");
      var pRepo = fetch(repoUrl).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; });
      var pLive = fetch(liveUrl).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; });
      return Promise.all([pRepo, pLive]).then(function (res) {
        var repoDoc = res[0];
        var liveResp = res[1];
        var base = (repoDoc && repoDoc.upcoming) ? repoDoc : tiboState.data;
        if (liveResp && liveResp.data) {
          tiboState.data = mergeLiveGptResetsStatus(base, liveResp);
          tiboState.source = "live";
        } else if (repoDoc && repoDoc.upcoming) {
          tiboState.data = applyExpiryGuard(repoDoc);
          tiboState.source = "repo";
        } else {
          tiboState.source = "fallback";
        }
        renderPinBar();
        onData(tiboState.data, tiboState.source);
        return tiboState.data;
      });
    }

    refresh(false);
    if (typeof setInterval === "function") {
      setInterval(tickPinCountdown, 1000);
    }

    return {
      refresh: function (forceLive) { tiboState.dismissed = false; return refresh(forceLive); },
      getState: function () { return tiboState; },
      tick: tickPinCountdown
    };
  }

  global.CodexHub = {
    FEED_URL: FEED_URL,
    OPENAI_STATUS_URL: OPENAI_STATUS_URL,
    PRICE_REFRESH_SEC: PRICE_REFRESH_SEC,
    PRICE_STALE_SEC: PRICE_STALE_SEC,
    FALLBACK_ITEMS: FALLBACK_ITEMS,
    FALLBACK_TIBO: FALLBACK_TIBO,
    pad2: pad2,
    escHtml: escHtml,
    fmtYuan: fmtYuan,
    fmtCstIso: fmtCstIso,
    fmtCountdownHMS: fmtCountdownHMS,
    utmLink: utmLink,
    applyExpiryGuard: applyExpiryGuard,
    mergeLiveGptResetsStatus: mergeLiveGptResetsStatus,
    solveBestCredits: solveBestCredits,
    recommendByBudget: recommendByBudget,
    createPriceController: createPriceController,
    initGlobalTibo: initGlobalTibo
  };
})(typeof window !== "undefined" ? window : globalThis);
