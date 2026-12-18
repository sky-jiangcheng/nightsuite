/**
 * NightSuite 共享公共逻辑（content script / popup 通用）
 *
 * 被两个扩展以 <script> 方式各自打包引入：
 *   - DarkInvert Extension/content.js
 *   - WarmNight Extension/content.js
 *   - 两个 popup/popup.js
 *
 * 这里只放两边完全一致、不随滤镜模式变化的工具函数：
 * 白名单归一化、宿主判断、白名单命中、数值钳制、时间格式校验、
 * 广播状态变更消息、读取当前标签页宿主。
 *
 * 不依赖任何扩展私有状态，可安全被两个 Target 同时引用。
 */
(function (global) {
  "use strict";

  /** 读取当前页面/标签页宿主名，失败返回空串。 */
  function currentHost() {
    try {
      return location.hostname;
    } catch (_) {
      return "";
    }
  }

  /** 归一化白名单：去空格、转小写、过滤空项。 */
  function normalizeWhitelist(list) {
    return Array.isArray(list)
      ? list.map((s) => String(s || "").trim().toLowerCase()).filter(Boolean)
      : [];
  }

  /** 判断宿主是否命中白名单（域名或其子域）。 */
  function isWhitelisted(host, whitelist) {
    const h = String(host || "").toLowerCase();
    return (whitelist || []).some((entry) => h === entry || h.endsWith("." + entry));
  }

  /** 把数值钳到 [min, max]；非法值回退 fallback。 */
  function clampNumber(value, min, max, fallback) {
    const n = Number(value);
    if (Number.isNaN(n)) return fallback;
    return Math.min(max, Math.max(min, n));
  }

  /** 校验 24h 时间格式 HH:MM。 */
  function isValidTime(hhmm) {
    return /^([01]?\d|2[0-3]):[0-5]\d$/.test(String(hhmm || ""));
  }

  /** 把 HH:MM 转成当日分钟数。 */
  function toMinutes(hhmm) {
    const [h, m] = String(hhmm || "").split(":").map(Number);
    return ((h || 0) * 60 + (m || 0)) % 1440;
  }

  /**
   * 向所有标签页广播一次状态变更消息。
   * 消息类型由调用方传入；忽略无 content script 页面的 lastError。
   */
  function broadcastState(messageType, state) {
    if (typeof chrome === "undefined" || !chrome.tabs) return;
    chrome.tabs.query({}, (tabs) => {
      (tabs || []).forEach((tab) => {
        chrome.tabs.sendMessage(tab.id, { type: messageType, state }, () => {
          void chrome.runtime.lastError;
        });
      });
    });
  }

  /** 读取当前活动标签页宿主（popup 场景）。 */
  function activeTabHost() {
    return new Promise((resolve) => {
      if (typeof chrome === "undefined" || !chrome.tabs) return resolve("");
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

  global.NightSuiteCommon = {
    currentHost,
    normalizeWhitelist,
    isWhitelisted,
    clampNumber,
    isValidTime,
    toMinutes,
    broadcastState,
    activeTabHost,
  };
})(this);
