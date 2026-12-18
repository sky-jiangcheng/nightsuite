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
  chrome.tabs.query({}, (tabs) => {
    (tabs || []).forEach((tab) => {
      chrome.tabs.sendMessage(tab.id, { type: "DI_STATE_UPDATED", state }, () => {
        /* 忽略无 content script 的页面报错 */
        void chrome.runtime.lastError;
      });
    });
  });
}

function saveAndApply() {
  state = { ...DEFAULTS, ...readUI() };
  chrome.storage.sync.set(state, () => {
    broadcast();
  });
}

async function currentHost() {
  return new Promise((resolve) => {
    chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
      const url = tabs[0] && tabs[0].url;
      if (!url) return resolve("");
      try {
        resolve(new URL(url).hostname);
      } catch (_) {
        resolve("");
      }
    });
  });
}

els.brightness.addEventListener("input", () => {
  els.brightnessVal.textContent = els.brightness.value;
});
els.contrast.addEventListener("input", () => {
  els.contrastVal.textContent = els.contrast.value;
});
els.invert.addEventListener("input", () => {
  els.invertVal.textContent = els.invert.value;
});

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
