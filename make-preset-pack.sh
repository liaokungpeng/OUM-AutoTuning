#!/usr/bin/env bash
# 把当前目录打成一个 .oudep 预设包。
#
# 用法：
#   mkdir 我的预设 && cd 我的预设
#   写两个文件：oudep.yaml（name: 你的包名）和 autotune.yaml（预设列表）
#   bash make-preset-pack.sh            # 生成 你的包名.oudep
#   bash make-preset-pack.sh out.oudep  # 指定输出文件名
set -euo pipefail

if [ ! -f oudep.yaml ]; then
  echo "缺少 oudep.yaml（至少写一行：name: 你的包名）" >&2
  exit 1
fi
if [ ! -f autotune.yaml ]; then
  echo "缺少 autotune.yaml（预设列表）" >&2
  exit 1
fi

name=$(sed -n 's/^name:[[:space:]]*//p' oudep.yaml | head -1 | tr -d '\r' | sed 's/[[:space:]]*$//')
if [ -z "$name" ]; then
  echo "oudep.yaml 里没有 name:" >&2
  exit 1
fi
out=${1:-$name.oudep}

python3 - "$name" "$out" <<'PY'
import os, sys, zipfile

name, out = sys.argv[1], sys.argv[2]
out_abs = os.path.abspath(out)
count = 0
with zipfile.ZipFile(out_abs, "w", zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk("."):
        dirs[:] = [d for d in sorted(dirs) if not d.startswith(".")]
        for f in sorted(files):
            path = os.path.join(root, f)
            if os.path.abspath(path) == out_abs or f.lower().endswith(".oudep"):
                continue
            # 直接放在压缩包根目录：手机安装器要求 oudep.yaml 在根部，
            # 套一层文件夹会提示 missing oudep.yaml。
            arc = os.path.normpath(os.path.relpath(path, "."))
            z.write(path, arc)
            count += 1
print(f"已生成 {out}（{count} 个文件，{os.path.getsize(out_abs)} 字节）")
print("传到手机上：首页 → 歌手管理（麦克风图标）→ 右上角扩展图标 → 依赖管理 → 右下角 + → 选这个文件")
PY
