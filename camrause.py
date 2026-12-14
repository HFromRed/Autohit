#!/usr/bin/env python3

import sys

import cv2
import rclpy
from cv_bridge import CvBridge
from rclpy.node import Node
from sensor_msgs.msg import Image

TEXT = "LOVE_FOREVER"
TOPIC = "/image_raw"
TIMER_PERIOD = 0.03  # 约 33fps


def open_camera(index=0):
  
    candidates = [index] + [i for i in range(4) if i != index]
    for idx in candidates:
        cap = cv2.VideoCapture(idx, cv2.CAP_V4L2)
        if not cap.isOpened():
            cap.release()
            continue
        cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*"MJPG"))
        cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
        cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
        return cap, idx
    return None, None


class CameraNode(Node):
    def __init__(self, cap, index):
        super().__init__("camera_publisher")
        self.pub = self.create_publisher(Image, TOPIC, 10)
        self.bridge = CvBridge()
        self.cap = cap
        self.frame_count = 0
        self.timer = self.create_timer(TIMER_PERIOD, self.timer_cb)
        self.get_logger().info(
            f"摄像头已打开喵呜：/dev/video{index}，发布话题 {TOPIC}；按 q 退出"
        )

    def timer_cb(self):
        ok, frame = self.cap.read()
        if not ok or frame is None:
            # 只在开头和每隔一段时间提示，避免刷屏
            if self.frame_count % 100 == 0:
                self.get_logger().warning("失败喵")
            self.frame_count += 1
            return

        cv2.putText(
            frame, TEXT, (20, 40),
            cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 255, 0), 2,
        )

        msg = self.bridge.cv2_to_imgmsg(frame, "bgr8")
        msg.header.stamp = self.get_clock().now().to_msg()
        msg.header.frame_id = "camera"
        self.pub.publish(msg)

        cv2.imshow("Camera", frame)
        self.frame_count += 1
        if cv2.waitKey(1) & 0xFF == ord("q"):
            self.get_logger().info("收到 q 喵呜，正在退出")
            rclpy.shutdown()


def main():
    rclpy.init()

    cap, index = open_camera(0)
    if cap is None:
        print(
            "[错误喵呜] ",
            file=sys.stderr,
        )
        rclpy.shutdown()
        return 1

    node = CameraNode(cap, index)
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        node.get_logger().info("收到 Ctrl+C，正在退出喵呜")
    finally:
        cap.release()
        cv2.destroyAllWindows()
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()
    return 0


if __name__ == "__main__":
    sys.exit(main())
