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
  nightStart: $("nightStart"),
  nightEnd: $("nightEnd"),
  warmth: $("warmth"),
  warmthVal: $("warmthVal"),
  brightness: $("brightness"),
  brightnessVal: $("brightnessVal"),
  tintAlpha: $("tintAlpha"),
  tintAlphaVal: $("tintAlphaVal"),
  whitelist: $("whitelist"),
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
  chrome.tabs.query({}, (tabs) => {
    (tabs || []).forEach((tab) => {
      chrome.tabs.sendMessage(tab.id, { type: "WN_STATE_UPDATED", state }, () => {
        void chrome.runtime.lastError;
      });
    });
  });
}

function saveAndApply() {
  state = { ...DEFAULTS, ...readUI() };
  chrome.storage.sync.set(state, () => broadcast());
}

async function currentHost() {
  return new Promise((resolve) => {
    chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
      const url = tabs[0] && tabs[0].url;
      if (!url) return resolve("");
      try { resolve(new URL(url).hostname); } catch (_) { resolve(""); }
    });
  });
}

els.warmth.addEventListener("input", () => els.warmthVal.textContent = els.warmth.value);
els.brightness.addEventListener("input", () => els.brightnessVal.textContent = els.brightness.value);
els.tintAlpha.addEventListener("input", () => els.tintAlphaVal.textContent = els.tintAlpha.value);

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

els.toggleCurrent.addEventListener("click", async () => {
  const host = await currentHost();
  if (!host) return;
  let list = readWhitelist();
  if (list.includes(host)) {
    list = list.filter((h) => h !== host);
  } else {
    list.push(host);
  }
  els.whitelist.value = list.join("\n");
  renderToggle(host);
});

els.save.addEventListener("click", saveAndApply);

chrome.storage.sync.get(DEFAULTS, async (saved) => {
  state = { ...DEFAULTS, ...saved };
  syncUI();
  renderToggle(await currentHost());
});
