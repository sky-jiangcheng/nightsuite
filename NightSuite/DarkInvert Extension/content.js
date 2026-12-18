/**
 * Dark Invert content script
 * 思路：在 <html> 上挂一个 CSS filter 做整体反色，
 * 再对 img / picture / video / svg / canvas 二次反色（hue-rotate 180 + invert），
 * 避免图片颜色发灰发怪。
 * 偏好存在 chrome.storage.sync，popup 改动后主动发消息让页面重算。
 */

const STYLE_ID = "__dark-invert-style";
const DEFAULTS = {
  enabled: true,
  brightness: 100,      // 百分比
  contrast: 100,       // 百分比
  invert: 100,         // 反色强度 0-100
  excludeImages: true, // 图片/视频二次反色
  whitelist: []        // 命中的域名不生效
};

let state = { ...DEFAULTS };

function currentHost() {
  try {
    return location.hostname;
  } catch (_) {
    return "";
  }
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

function buildFilter() {
  const b = state.brightness / 100;
  const c = state.contrast / 100;
  const i = state.invert / 100;
  // 整体反色 + 亮度 + 对比度
  return `invert(${i}) brightness(${b}) contrast(${c})`;
}

function apply() {
  let style = document.getElementById(STYLE_ID);
  if (!style) {
    style = document.createElement("style");
    style.id = STYLE_ID;
    document.documentElement.appendChild(style);
  }

  const host = currentHost();
  const active = state.enabled && !isWhitelisted(host);

  if (!active) {
    style.textContent = "";
    document.documentElement.style.filter = "";
    return;
  }

  const filter = buildFilter();
  style.textContent = `
    html { filter: ${filter} !important; }
    ${state.excludeImages ? `
      img, picture, video, svg, canvas, [style*="background-image"] {
        filter: invert(1) hue-rotate(180deg) !important;
      }
    ` : ""}
  `;
}

function normalize(next) {
  const merged = { ...DEFAULTS, ...(next || {}) };
  merged.whitelist = normalizeWhitelist(merged.whitelist);
  merged.brightness = Number(merged.brightness) || DEFAULTS.brightness;
  merged.contrast = Number(merged.contrast) || DEFAULTS.contrast;
  merged.invert = Math.min(100, Math.max(0, Number(merged.invert) || 0));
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
  if (msg.type === "DI_STATE_UPDATED") {
    state = normalize(msg.state);
    apply();
  }
});

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", load);
} else {
  load();
}
