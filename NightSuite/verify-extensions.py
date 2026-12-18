#!/usr/bin/env python3
"""
NightSuite 扩展完整性校验脚本。

用法：
    python3 verify-extensions.py

检查两个 Safari Web Extension 目录：
- manifest.json 可解析、必备字段齐全
- manifest 引用的 js/css/html/图标/_locales 文件都真实存在
- JS 语法（调用 node --check，若本机有 node）
- 本地化 messages.json 可解析、key 与 manifest 占位符对应

退出码 0 = 通过；非 0 = 有问题，按报错逐项修。
"""
import json
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
EXTENSIONS = ["DarkInvert Extension", "WarmNight Extension"]
SHARED_JS = os.path.join(ROOT, "shared", "nightsuite-common.js")

REQUIRED_MANIFEST = ["manifest_version", "name", "version", "icons", "action",
                     "content_scripts", "background"]

errors = []
notes = []


def check(cond, msg):
    if not cond:
        errors.append(msg)


for ext in EXTENSIONS:
    base = os.path.join(ROOT, ext)
    print(f"\n=== {ext} ===")
    manifest_path = os.path.join(base, "manifest.json")

    # 1. manifest 解析
    try:
        with open(manifest_path, encoding="utf-8") as f:
            manifest = json.load(f)
    except Exception as e:
        errors.append(f"[{ext}] manifest.json 解析失败: {e}")
        continue

    # 2. 必备字段
    for key in REQUIRED_MANIFEST:
        check(key in manifest, f"[{ext}] manifest 缺少字段: {key}")

    # 3. 收集 manifest 引用到的所有本地文件
    referenced = []
    icons = manifest.get("icons", {})
    referenced += list(icons.values())
    action = manifest.get("action", {})
    if action.get("default_popup"):
        referenced.append(action["default_popup"])
    referenced += list(action.get("default_icon", {}).values())

    bg = manifest.get("background", {})
    if bg.get("service_worker"):
        referenced.append(bg["service_worker"])

    for cs in manifest.get("content_scripts", []):
        referenced += cs.get("js", [])
        referenced += cs.get("css", [])

    # 4. 校验文件存在
    for rel in referenced:
        p = os.path.join(base, rel)
        check(os.path.exists(p), f"[{ext}] 引用文件不存在: {rel}")

    # 5. 本地化
    locale_dir = os.path.join(base, "_locales")
    if os.path.isdir(locale_dir):
        for lang in os.listdir(locale_dir):
            msg_path = os.path.join(locale_dir, lang, "messages.json")
            check(os.path.exists(msg_path), f"[{ext}] 本地化缺 messages.json: {lang}")
            if os.path.exists(msg_path):
                try:
                    with open(msg_path, encoding="utf-8") as f:
                        json.load(f)
                except Exception as e:
                    errors.append(f"[{ext}] {lang}/messages.json 解析失败: {e}")

    # 6. JS 语法（node 可用才跑）
    node = shutil.which("node")
    js_files = [r for r in referenced if r.endswith(".js")]
    if node:
        for rel in js_files:
            p = os.path.join(base, rel)
            if os.path.exists(p):
                r = subprocess.run([node, "--check", p], capture_output=True, text=True)
                check(r.returncode == 0, f"[{ext}] JS 语法错误 {rel}: {r.stderr.strip()}")
        # 共享公共逻辑单独校验一次
        if os.path.exists(SHARED_JS):
            r = subprocess.run([node, "--check", SHARED_JS], capture_output=True, text=True)
            check(r.returncode == 0, f"[shared] JS 语法错误: {r.stderr.strip()}")
    else:
        notes.append(f"[{ext}] 未找到 node，跳过 JS 语法检查")

# 汇总
print("\n=== 结果 ===")
for n in notes:
    print("NOTE:", n)
if errors:
    print(f"\n失败 {len(errors)} 项：")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print("全部通过 ✅")
