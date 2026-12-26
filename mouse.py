import sys
import serial
import serial.tools.list_ports
import pyautogui
import time
from datetime import datetime

pyautogui.PAUSE = 0
# 接続中のポート一覧を取得
ports = list(serial.tools.list_ports.comports())

if not ports:
    print("COMポートが1つも見つかりません。データ通信対応のUSBケーブルか確認してください。")
    sys.exit(1)

# 見つかったポートを表示し、micro:bitらしいものを探す
microbit_port = None
for p in ports:
    print(f"検出: {p.device} - {p.description},製造元:{p.manufacturer}")
    if input("このポートに接続しますか?(y/n)")=="y":
        microbit_port = p.device
        break
if microbit_port is None:
    print("micro:bitがありません。")
    sys.exit(1)
print(f"\n接続先: {microbit_port}")
ser = serial.Serial(microbit_port, 115200,timeout=1)

start=time.time()
try:
    ser.write("NData\n".encode("utf-8"))
    while True:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        try:
            if line == "DOWN":
                pyautogui.scroll(-100)
            elif line == "UP":
                pyautogui.scroll(100)
            elif line == "p1":
                pyautogui.hotkey("win","ctrl","t")
            elif line.startswith("Temp"):
                sys.stdout.write(
                    f"\rNow Temperature:{line[4:]} ({datetime.now().strftime("%Y-%m-%d %H:%M:%S")})"
                )
                sys.stdout.flush()
            if time.time()-start>=10:
                start=time.time()
                ser.write("NData\n".encode("utf-8"))
        except pyautogui.FailSafeException:
            pass
except KeyboardInterrupt:
    print("\n終了します")
finally:
    ser.close()
