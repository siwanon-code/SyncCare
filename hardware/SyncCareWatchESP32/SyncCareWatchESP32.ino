#include <WiFi.h>
#include <HTTPClient.h>

const char* WIFI_SSID = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";
const char* SERVER_BASE_URL = "http://192.168.1.10/synccare";
const char* DEVICE_API_KEY = "synccare-device-key-2026";

unsigned long lastPost = 0;
int batteryLevel = 87;

String macAddress() {
  return WiFi.macAddress();
}

bool postJson(const String& path, const String& json) {
  if (WiFi.status() != WL_CONNECTED) return false;
  HTTPClient http;
  String url = String(SERVER_BASE_URL) + path;
  http.begin(url);
  http.addHeader("Content-Type", "application/json");
  http.addHeader("X-DEVICE-KEY", DEVICE_API_KEY);
  int code = http.POST(json);
  String response = http.getString();
  Serial.printf("POST %s -> %d %s\n", path.c_str(), code, response.c_str());
  http.end();
  return code >= 200 && code < 300;
}

void registerDevice() {
  String json = "{";
  json += "\"mac_address\":\"" + macAddress() + "\",";
  json += "\"device_name\":\"SyncCare Watch\",";
  json += "\"firmware_version\":\"1.0.0\",";
  json += "\"connection_type\":\"wifi\"";
  json += "}";
  postJson("/api/device_register.php", json);
}

void postVitals() {
  // Replace these simulated values with real sensors:
  // MAX30102/MAX30105 for heart rate and SpO2.
  // DS18B20/MLX90614 for temperature.
  // MPU6050/accelerometer logic for fall detection and motion level.
  int heartRate = random(68, 77);
  int spo2 = random(96, 100);
  float temperature = random(363, 369) / 10.0;
  int fallDetected = 0;
  String motionLevel = "low";
  batteryLevel = max(80, batteryLevel - (random(0, 10) == 0 ? 1 : 0));

  String json = "{";
  json += "\"mac_address\":\"" + macAddress() + "\",";
  json += "\"heart_rate\":" + String(heartRate) + ",";
  json += "\"spo2\":" + String(spo2) + ",";
  json += "\"temperature\":" + String(temperature, 1) + ",";
  json += "\"battery_level\":" + String(batteryLevel) + ",";
  json += "\"fall_detected\":" + String(fallDetected) + ",";
  json += "\"motion_level\":\"" + motionLevel + "\"";
  json += "}";
  postJson("/api/vitals_insert.php", json);
}

void connectWiFi() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting WiFi");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.printf("\nConnected. MAC: %s IP: %s\n", macAddress().c_str(), WiFi.localIP().toString().c_str());
}

void setup() {
  Serial.begin(115200);
  randomSeed(esp_random());
  connectWiFi();
  registerDevice();
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    connectWiFi();
    registerDevice();
  }
  if (millis() - lastPost >= 10000) {
    lastPost = millis();
    postVitals();
  }
}
