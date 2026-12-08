#!/usr/bin/env bash
set -e

if ! python3 -c "import cv2" 2>/dev/null; then
    echo "==> 喵呜～，我来帮你安装依赖喵~"
    sudo apt update
    sudo apt install -y python3-opencv v4l-utils
else
    echo "==> 依赖已存在喵～,跳过安装"
fi
echo "==> 生成采集模块喵～ ~/camera_capture.py"
cat > ~/camera_capture.py << 'PYEOF'
import cv2

def open_camera(index=0, width=1280, height=720):
    cap = cv2.VideoCapture(index, cv2.CAP_V4L2)
    return cap
    

def read_frame(cap):
    ok, frame = cap.read()
    
    return frame

def release(cap):
    cap.release()

if __name__ == "__main__":
    cap = open_camera()
    try:
        while True:
            frame = read_frame(cap)
            cv2.putText(frame, "LOVE_FOREVER", (20, 40),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 255, 0), 2)
            cv2.imshow("Camera", frame)
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break
    finally:
        release(cap)
        cv2.destroyAllWindows()
PYEOF

echo "==> 运行演示喵"
python3 ~/camera_capture.py
