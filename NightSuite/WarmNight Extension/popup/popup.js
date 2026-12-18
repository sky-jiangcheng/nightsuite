const C = NightSuiteCommon;

const DEFAULTS = {
  enabled: true,
  autoSchedule: true,
  nightStart: "20:00",
  nightEnd: "07:00",
  warmth: 60,
  brightness: 100,
  tintAlpha: 18,
  whitelist: []
};

const $ = (id) => document.getElementById(id);

const els = {
  enabled: $("enabled"),
  autoSchedule: $("autoSchedule"),
  scheduleRow: $("scheduleRow"),
  nightStart: $("nightStart"),
  nightEnd: $("nightEnd"),
  warmth: $("warmth"),
  warmthVal: $("warmthVal"),
  brightness: $("brightness"),
  brightnessVal: $("brightnessVal"),
  tintAlpha: $("tintAlpha"),
  tintAlphaVal: $("tintAlphaVal"),
  whitelist: $("whitelist"),
  whitelistToggle: $("whitelistToggle"),
  whitelistBody: $("whitelistBody"),
  toggleCurrent: $("toggleCurrent"),
  save: $("save")
};

let state = { ...DEFAULTS };

function syncUI() {
  els.enabled.checked = state.enabled;
  els.autoSchedule.checked = state.autoSchedule;
  els.nightStart.value = state.nightStart;
  els.nightEnd.value = state.nightEnd;
  els.warmth.value = state.warmth;
  els.warmthVal.textContent = state.warmth;
  els.brightness.value = state.brightness;
  els.brightnessVal.textContent = state.brightness;
  els.tintAlpha.value = state.tintAlpha;
  els.tintAlphaVal.textContent = state.tintAlpha;
  els.whitelist.value = state.whitelist.join("\n");
  // 关闭自动定时时，时间选择器置灰
  els.scheduleRow.closest(".group")?.classList.toggle("schedule-disabled", !state.autoSchedule);
}

function readUI() {
  return {
    enabled: els.enabled.checked,
    autoSchedule: els.autoSchedule.checked,
    nightStart: els.nightStart.value || "20:00",
    nightEnd: els.nightEnd.value || "07:00",
    warmth: Number(els.warmth.value),
    brightness: Number(els.brightness.value),
    tintAlpha: Number(els.tintAlpha.value),
    whitelist: els.whitelist.value.split("\n").map((s) => s.trim()).filter(Boolean)
  };
}

function broadcast() {
  C.broadcastState("WN_STATE_UPDATED", state);
}

/** 读取当前 UI 合并进 state 并即时广播到页面（滑块/开关拖动即生效）。 */
function applyLive() {
  state = { ...DEFAULTS, ...readUI() };
  syncUI();
  broadcast();
}

function saveAndApply() {
  applyLive();
  chrome.storage.sync.set(state, () => broadcast());
}

function readWhitelist() {
  return els.whitelist.value.split("\n").map((s) => s.trim()).filter(Boolean);
}

function renderToggle(host) {
  if (!host) {
    els.toggleCurrent.disabled = true;
    els.toggleCurrent.textContent = "当前站点不可用";
    return;
  }
  const list = readWhitelist();
  const excluded = list.includes(host);
  els.toggleCurrent.disabled = false;
  els.toggleCurrent.textContent = excluded ? "从白名单移除" : "加入当前站点";
  els.toggleCurrent.classList.toggle("active", excluded);
}

els.warmth.addEventListener("input", () => els.warmthVal.textContent = els.warmth.value);
els.brightness.addEventListener("input", () => els.brightnessVal.textContent = els.brightness.value);
els.tintAlpha.addEventListener("input", () => els.tintAlphaVal.textContent = els.tintAlpha.value);

// 滑块/开关：拖动即时生效
els.warmth.addEventListener("change", applyLive);
els.brightness.addEventListener("change", applyLive);
els.tintAlpha.addEventListener("change", applyLive);
els.enabled.addEventListener("change", applyLive);
els.autoSchedule.addEventListener("change", applyLive);
els.nightStart.addEventListener("change", applyLive);
els.nightEnd.addEventListener("change", applyLive);

// 白名单折叠
els.whitelistToggle.addEventListener("click", () => {
  const collapsed = els.whitelistBody.classList.toggle("collapsed");
  els.whitelistToggle.textContent = collapsed ? "▸" : "▾";
  els.whitelistToggle.setAttribute("aria-expanded", String(!collapsed));
});

els.toggleCurrent.addEventListener("click", async () => {
  const host = await C.activeTabHost();
  if (!host) return;
  let list = readWhitelist();
  if (list.includes(host)) {
    list = list.filter((h) => h !== host);
  } else {
    list.push(host);
  }
  els.whitelist.value = list.join("\n");
  renderToggle(host);
  applyLive();
});

els.save.addEventListener("click", saveAndApply);

chrome.storage.sync.get(DEFAULTS, async (saved) => {
  state = { ...DEFAULTS, ...saved };
  syncUI();
  renderToggle(await C.activeTabHost());
});
