#include <DHT.h>

#define DHTPIN 2
#define DHTTYPE DHT11
#define BUZZER 8
#define TEMP_LIMITE 35.0
#define MQ4_AO A0
#define MQ4_DO 4
#define FUEGO_AO A1
#define FUEGO_DO 5

DHT dht(DHTPIN, DHTTYPE);
const unsigned long INTERVALO_LECTURA_MS = 3000;
unsigned long ultimaLecturaMs = 0;

void setup() {
  Serial.begin(9600);
  pinMode(BUZZER, OUTPUT);
  pinMode(MQ4_DO, INPUT_PULLUP);
  pinMode(FUEGO_DO, INPUT_PULLUP);
  digitalWrite(BUZZER, LOW);
  dht.begin();
}

void loop() {
  const unsigned long ahora = millis();
  if (ahora - ultimaLecturaMs < INTERVALO_LECTURA_MS) {
    return;
  }
  ultimaLecturaMs = ahora;

  float temperatura = dht.readTemperature();
  float humedad = dht.readHumidity();
  int mq4Analogico = analogRead(MQ4_AO);
  int mq4Digital = digitalRead(MQ4_DO);
  int fuegoAnalogico = analogRead(FUEGO_AO);
  int fuegoDigital = digitalRead(FUEGO_DO);
  bool gasDetectado = mq4Digital == LOW;
  bool fuegoDetectado = fuegoDigital == HIGH;

  bool temperaturaAlta = !isnan(temperatura) && temperatura >= TEMP_LIMITE;
  digitalWrite(BUZZER, (temperaturaAlta || gasDetectado || fuegoDetectado) ? HIGH : LOW);

  Serial.print("{\"temperatura\":");
  if (isnan(temperatura)) {
    Serial.print("null");
  } else {
    Serial.print(temperatura, 1);
  }
  Serial.print(",\"humedad\":");
  if (isnan(humedad)) {
    Serial.print("null");
  } else {
    Serial.print(humedad, 1);
  }
  Serial.print(",\"mq4_analogico\":");
  Serial.print(mq4Analogico);
  Serial.print(",\"mq4_digital\":");
  Serial.print(mq4Digital);
  Serial.print(",\"gas_detectado\":");
  Serial.print(gasDetectado ? "true" : "false");
  Serial.print(",\"fuego_analogico\":");
  Serial.print(fuegoAnalogico);
  Serial.print(",\"fuego_digital\":");
  Serial.print(fuegoDigital);
  Serial.print(",\"fuego_detectado\":");
  Serial.print(fuegoDetectado ? "true" : "false");
  if (isnan(temperatura) || isnan(humedad)) {
    Serial.print(",\"error\":\"Error al leer el DHT11\"");
  }
  Serial.println("}");
}
