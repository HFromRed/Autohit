#!/usr/bin/env bash
# 在真实桌面终端（Ctrl+Alt+T 打开的普通终端）运行，一站式诊断摄像头并尝试显示画面。
# 用法：bash check_camera.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========== 1. 摄像头设备节点 =========="
ls -l /dev/video* 2>&1 || echo "!! 没有 /dev/video* 节点"

echo
echo "========== 2. V4L2 设备列表 =========="
v4l2-ctl --list-devices 2>&1 || echo "(v4l2-ctl 不可用，可跳过)"

echo
echo "========== 3. 当前用户所属组 =========="
id -nG
if id -nG | tr ' ' '\n' | grep -qx video; then
    echo "OK: 当前用户在 video 组"
else
    echo "!! 当前用户不在 video 组，可能需要：sudo usermod -aG video \$USER（然后重新登录）"
fi

echo
echo "========== 4. 设备是否被其他程序占用 =========="
if command -v fuser >/dev/null 2>&1; then
    fuser -v /dev/video* 2>&1 || echo "(未被占用或 fuser 无输出)"
else
    echo "(fuser 不可用，跳过；可关掉会议软件后再试)"
fi

echo
echo "========== 5. 尝试用 V4L2 打开并显示画面 =========="
echo "如果窗口弹出并显示 LOVE_FOREVER，按 q 退出。"
bash "$SCRIPT_DIR/camrause.sh"
