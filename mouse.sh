#!/usr/bin/env bash
set -euo pipefail

cd "$(cd "$(dirname "$0")" && pwd)"

if command -v python3 >/dev/null 2>&1; then
  PYTHON=python3
else
  PYTHON=python
fi

if [ ! -d "mouseVenv" ]; then
  "$PYTHON" -m venv mouseVenv
fi

if ! ./mouseVenv/bin/python -c 'import importlib.util; raise SystemExit(not all(importlib.util.find_spec(name) for name in ("pyautogui", "serial")))' >/dev/null 2>&1; then
  ./mouseVenv/bin/python -m pip install pyautogui pyserial >/dev/null
fi

TARGET_USER="${SUDO_USER:-$USER}"
if ! getent group dialout >/dev/null; then
  echo "dialoutグループが存在しません"
  echo "作成してください"
  exit 1
elif ! id -nG "$TARGET_USER" | grep -qw "dialout"; then
  echo "シリアル通信に必要な dialout グループへこのユーザーを追加しますか？"
  read -r -p "[y/N] " answer
  if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
    exit 0
  fi
  sudo usermod -aG dialout "$TARGET_USER"
fi

DISPLAY="${DISPLAY:-:0}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
XAUTH="${XAUTHORITY:-$(ps -o args= -C Xwayland | sed -n 's/.*-auth \([^ ]*\).*/\1/p' | head -n 1)}"
XAUTH="${XAUTH:-$TARGET_HOME/.Xauthority}"

run_xhost() {
  if [ "$EUID" -eq 0 ]; then
    sudo -u "$TARGET_USER" env DISPLAY="$DISPLAY" XAUTHORITY="$XAUTH" xhost "$@"
  else
    DISPLAY="$DISPLAY" XAUTHORITY="$XAUTH" xhost "$@"
  fi
}

if ! command -v xhost >/dev/null 2>&1; then
  echo "xhost が見つかりません。X11ユーティリティをインストールしてください。"
  exit 1
fi

if ! run_xhost "+si:localuser:$TARGET_USER" >/dev/null; then
  echo "X11ディスプレイへのアクセスを許可できませんでした。DISPLAYとXAUTHORITYを確認してください。"
  exit 1
fi
cleanup_xhost() {
  run_xhost "-si:localuser:$TARGET_USER" >/dev/null 2>&1 || true
}
trap cleanup_xhost EXIT

if [ "$EUID" -eq 0 ] || ! groups | grep -qw "dialout"; then
  echo "dialout権限で実行します。"
  sudo -u "$TARGET_USER" env DISPLAY="$DISPLAY" XAUTHORITY="$XAUTH" ./mouseVenv/bin/python mouse_linux.py
else
  ./mouseVenv/bin/python mouse_linux.py
fi
