#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

const int blinkSensorPin = 3;  // GPIO3: حساس البربشة IR
const int mistPin = 4;         // GPIO4: خرج الرذاذ
const int ldrPin = 2;          // GPIO2: حساس الإضاءة LDR

const unsigned long interval = 5000;
const unsigned long debounceMs = 50;
int BLINK_RATE_THRESHOLD = 10;
const int LIGHT_THRESHOLD_LDR = 500;

#define SERVICE_UUID        "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHAR_NOTIFY_UUID    "beb5483e-36e1-4688-b7f5-ea07361b26a8"
#define CHAR_WRITE_UUID     "cba1d466-344c-4be3-ab3f-189f80dd7518"

BLEServer* pServer = NULL;
BLECharacteristic* pNotifyCharacteristic = NULL;
bool deviceConnected = false;

int lastState = LOW;
int blinkCount = 0;
unsigned long previousMillis = 0;
unsigned long lastBlinkTime = 0;
bool isManualSpraying = false;
unsigned long manualSprayStart = 0;

void sendBLEData(const char* eventType, int blinks, int lightVal, bool mistOn) {
  if (deviceConnected && pNotifyCharacteristic != NULL) {
    int luxApprox = map(lightVal, 0, 4095, 0, 1000);
    char payload[120];
    snprintf(payload, sizeof(payload),
             "{\"event\":\"%s\",\"blinks\":%d,\"ldr\":%d,\"lux\":%d,\"spray\":%d}",
             eventType, blinks, lightVal, luxApprox, mistOn ? 1 : 0);
    pNotifyCharacteristic->setValue(payload);
    pNotifyCharacteristic->notify();
  }
}

class MyServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* pServer) { deviceConnected = true; }
  void onDisconnect(BLEServer* pServer) { deviceConnected = false; BLEDevice::startAdvertising(); }
};

class MyCommandCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pCharacteristic) {
    String rxValue = pCharacteristic->getValue();
    if (rxValue == "SPRAY") {
      isManualSpraying = true;
      manualSprayStart = millis();
      digitalWrite(mistPin, HIGH);
      sendBLEData("MANUAL_SPRAY_ON", blinkCount, analogRead(ldrPin), true);
    }
  }
};

void setup() {
  Serial.begin(115200);
  pinMode(blinkSensorPin, INPUT);
  pinMode(mistPin, OUTPUT);
  digitalWrite(mistPin, LOW);

  BLEDevice::init("HydroLens-GL-SYS-9021");
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  BLEService* pService = pServer->createService(SERVICE_UUID);
  pNotifyCharacteristic = pService->createCharacteristic(
    CHAR_NOTIFY_UUID, BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY
  );
  pNotifyCharacteristic->addDescriptor(new BLE2902());

  BLECharacteristic* pWriteCharacteristic = pService->createCharacteristic(
    CHAR_WRITE_UUID, BLECharacteristic::PROPERTY_WRITE
  );
  pWriteCharacteristic->setCallbacks(new MyCommandCallbacks());

  pService->start();
  BLEAdvertising* pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(true);
  BLEDevice::startAdvertising();
}

void loop() {
  unsigned long now = millis();

  if (isManualSpraying) {
    if (now - manualSprayStart >= 5000) {
      digitalWrite(mistPin, LOW);
      isManualSpraying = false;
      sendBLEData("MANUAL_SPRAY_OFF", blinkCount, analogRead(ldrPin), false);
    }
    return;
  }

  int sensorValue = digitalRead(blinkSensorPin);
  if (sensorValue == HIGH && lastState == LOW && now - lastBlinkTime >= debounceMs) {
    blinkCount++;
    lastBlinkTime = now;
  }
  lastState = sensorValue;

  if (now - previousMillis >= interval) {
    previousMillis = now;
    int currentLight = analogRead(ldrPin);
    bool isDryEyes = (blinkCount < BLINK_RATE_THRESHOLD);
    bool activateMist = isDryEyes;

    digitalWrite(mistPin, activateMist ? HIGH : LOW);
    sendBLEData("PERIODIC_REPORT", blinkCount, currentLight, activateMist);
    blinkCount = 0;
  }
}
