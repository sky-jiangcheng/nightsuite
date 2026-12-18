const C = NightSuiteCommon;

const DEFAULTS = {
  enabled: true,
  brightness: 100,
  contrast: 100,
  invert: 100,
  excludeImages: true,
  whitelist: []
};

const $ = (id) => document.getElementById(id);

const els = {
  enabled: $("enabled"),
  brightness: $("brightness"),
  brightnessVal: $("brightnessVal"),
  contrast: $("contrast"),
  contrastVal: $("contrastVal"),
  invert: $("invert"),
  invertVal: $("invertVal"),
  excludeImages: $("excludeImages"),
  whitelist: $("whitelist"),
  whitelistToggle: $("whitelistToggle"),
  whitelistBody: $("whitelistBody"),
  toggleCurrent: $("toggleCurrent"),
  save: $("save")
};

let state = { ...DEFAULTS };

function syncUI() {
  els.enabled.checked = state.enabled;
  els.brightness.value = state.brightness;
  els.brightnessVal.textContent = state.brightness;
  els.contrast.value = state.contrast;
  els.contrastVal.textContent = state.contrast;
  els.invert.value = state.invert;
  els.invertVal.textContent = state.invert;
  els.excludeImages.checked = state.excludeImages;
  els.whitelist.value = state.whitelist.join("\n");
}

function readUI() {
  return {
    enabled: els.enabled.checked,
    brightness: Number(els.brightness.value),
    contrast: Number(els.contrast.value),
    invert: Number(els.invert.value),
    excludeImages: els.excludeImages.checked,
    whitelist: els.whitelist.value
      .split("\n")
      .map((s) => s.trim())
      .filter(Boolean)
  };
}

function broadcast() {
  C.broadcastState("DI_STATE_UPDATED", state);
}

/** 读取当前 UI 合并进 state 并即时广播到页面（滑块/开关拖动即生效）。 */
function applyLive() {
  state = { ...DEFAULTS, ...readUI() };
  broadcast();
}

function saveAndApply() {
  applyLive();
  chrome.storage.sync.set(state, () => {
    broadcast();
  });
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

// 滑块/开关：拖动即时生效，无需点保存
els.brightness.addEventListener("input", () => {
  els.brightnessVal.textContent = els.brightness.value;
  applyLive();
});
els.contrast.addEventListener("input", () => {
  els.contrastVal.textContent = els.contrast.value;
  applyLive();
});
els.invert.addEventListener("input", () => {
  els.invertVal.textContent = els.invert.value;
  applyLive();
});
els.enabled.addEventListener("change", applyLive);
els.excludeImages.addEventListener("change", applyLive);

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
