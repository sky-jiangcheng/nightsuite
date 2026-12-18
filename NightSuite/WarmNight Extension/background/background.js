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

chrome.runtime.onInstalled.addListener(() => {
  chrome.storage.sync.get(DEFAULTS, (saved) => {
    chrome.storage.sync.set({ ...DEFAULTS, ...saved });
  });
});
