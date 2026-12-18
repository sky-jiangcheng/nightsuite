/**
 * Dark Invert background service worker
 * 负责默认偏好初始化；popup 改动后通过消息广播给所有页面。
 */

const DEFAULTS = {
  enabled: true,
  brightness: 100,
  contrast: 100,
  invert: 100,
  excludeImages: true,
  whitelist: []
};

chrome.runtime.onInstalled.addListener(() => {
  chrome.storage.sync.get(DEFAULTS, (saved) => {
    chrome.storage.sync.set({ ...DEFAULTS, ...saved });
  });
});
