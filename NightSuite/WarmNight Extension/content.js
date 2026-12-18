/**
 * Warm Night content script
 * 思路：不反色，在 <html> 上叠一个暖色滤镜（sepia + hue-rotate + 亮度），
 * 再用一个半透明暖色 overlay 均匀压一层底色。
 * 支持按时间段自动切换：nightStart ~ nightEnd 之间用夜间色温，白天用偏冷/无色。
 */

const STYLE_ID = "__warm-night-style";
const DEFAULTS = {
  enabled: true,
  autoSchedule: true,
  nightStart: "20:00", // 24h
  nightEnd: "07:00",
  warmth: 60,         // 0-100 暖色强度
  brightness: 100,    // 百分比
  tintAlpha: 18,      // 暖色蒙层透明度 0-100
  whitelist: []
};

let state = { ...DEFAULTS };

function currentHost() {
  try { return location.hostname; } catch (_) { return ""; }
}

function normalizeWhitelist(list) {
  return Array.isArray(list)
    ? list.map((s) => String(s || "").trim().toLowerCase()).filter(Boolean)
    : [];
}

function isWhitelisted(host) {
  const h = host.toLowerCase();
  return state.whitelist.some((entry) => h === entry || h.endsWith("." + entry));
}

function toMinutes(hhmm) {
  const [h, m] = String(hhmm || "").split(":").map(Number);
  return ((h || 0) * 60 + (m || 0)) % 1440;
}

function isValidTime(hhmm) {
  return /^([01]?\d|2[0-3]):[0-5]\d$/.test(String(hhmm || ""));
}

function isNightNow() {
  if (!state.autoSchedule) return true; // 手动模式：一直按夜间强度
  if (!isValidTime(state.nightStart) || !isValidTime(state.nightEnd)) return true;
  const now = new Date();
  const cur = now.getHours() * 60 + now.getMinutes();
  const start = toMinutes(state.nightStart);
  const end = toMinutes(state.nightEnd);
  if (start === end) return true;
  if (start < end) return cur >= start && cur < end;
  // 跨夜：20:00 -> 07:00
  return cur >= start || cur < end;
}

function buildFilter() {
  const w = state.warmth / 100;
  const b = state.brightness / 100;
  // sepia 制造暖黄，hue-rotate 把偏橙推向深红/琥珀；warmth 越高越暖
  return `sepia(${0.35 * w}) hue-rotate(${-12 * w}deg) brightness(${b}) saturate(${1 + 0.2 * w})`;
}

function apply() {
  let style = document.getElementById(STYLE_ID);
  if (!style) {
    style = document.createElement("style");
    style.id = STYLE_ID;
    document.documentElement.appendChild(style);
  }

  const host = currentHost();
  const active = state.enabled && !isWhitelisted(host) && isNightNow();

  if (!active) {
    style.textContent = "";
    document.documentElement.style.filter = "";
    let overlay = document.getElementById("__warm-night-overlay");
    if (overlay) overlay.remove();
    return;
  }

  const filter = buildFilter();
  const alpha = state.tintAlpha / 100;
  style.textContent = `
    html { filter: ${filter} !important; }
    #__warm-night-overlay {
      position: fixed;
      inset: 0;
      z-index: 2147483646;
      pointer-events: none;
      background: rgba(120, 60, 20, ${alpha});
      mix-blend-mode: multiply;
    }
  `;

  let overlay = document.getElementById("__warm-night-overlay");
  if (!overlay) {
    overlay = document.createElement("div");
    overlay.id = "__warm-night-overlay";
    document.documentElement.appendChild(overlay);
  }
}

function normalize(next) {
  const merged = { ...DEFAULTS, ...(next || {}) };
  merged.whitelist = normalizeWhitelist(merged.whitelist);
  merged.warmth = Math.min(100, Math.max(0, Number(merged.warmth) || 0));
  merged.brightness = Number(merged.brightness) || DEFAULTS.brightness;
  merged.tintAlpha = Math.min(100, Math.max(0, Number(merged.tintAlpha) || 0));
  if (!isValidTime(merged.nightStart)) merged.nightStart = DEFAULTS.nightStart;
  if (!isValidTime(merged.nightEnd)) merged.nightEnd = DEFAULTS.nightEnd;
  return merged;
}

function load() {
  chrome.storage.sync.get(DEFAULTS, (saved) => {
    state = normalize(saved);
    apply();
  });
}

chrome.runtime.onMessage.addListener((msg) => {
  if (!msg || typeof msg !== "object") return;
  if (msg.type === "WN_STATE_UPDATED") {
    state = normalize(msg.state);
    apply();
  }
});

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", load);
} else {
  load();
}

// 定时重算，保证跨点自动切换
setInterval(apply, 60 * 1000);
