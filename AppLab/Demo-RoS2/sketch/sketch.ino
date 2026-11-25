#include <Arduino_RouterBridge_ROS.h>

#define COMMAND_TIMEOUT_MS 600

static volatile uint32_t last_command_ms = 0;
static volatile bool drive_requested = false;

void receiveVelocity(geometry_msgs::msg::Twist* msg, void* arg) {
  (void)arg;
  drive_requested = (msg->linear.x != 0.0 || msg->angular.z != 0.0);
  last_command_ms = millis();
}

class WorkshopDrive : public ros2ino::Node {
public:
  WorkshopDrive() : Node("ventunoq_arduino_drive") {
    command_subscriber_ = create_subscription<geometry_msgs::msg::Twist>(
        "/workshop/cmd_vel", (ros2ino::CallBack)receiveVelocity, nullptr);
    Monitor.println(command_subscriber_ ?
        "Subscribed to /workshop/cmd_vel" :
        "Failed to subscribe to /workshop/cmd_vel");
  }

private:
  ros2ino::Subscriber<geometry_msgs::msg::Twist>* command_subscriber_ = nullptr;
};

void setup() {
  Bridge.begin();
  Monitor.begin(115200);
  pinMode(LED_BUILTIN, OUTPUT);
  digitalWrite(LED_BUILTIN, LOW);
  while (!ros2ino::available()) {
    Monitor.println("Waiting for the ROS 2 proxy");
    delay(1000);
  }
  Monitor.println("VENTUNO Q Arduino ROS drive subscriber ready");
}

void loop() {
  static WorkshopDrive node;
  ros2ino::spin(&node);
  const bool command_is_fresh = millis() - last_command_ms <= COMMAND_TIMEOUT_MS;
  digitalWrite(LED_BUILTIN,
      command_is_fresh && drive_requested ? HIGH : LOW);
}
