#include <DHT.h>

#define DHTPIN 2
#define DHTTYPE DHT11
#define BUZZER 8
#define TEMP_LIMITE 35.0

DHT dht(DHTPIN, DHTTYPE);

void setup() {
  Serial.begin(9600);
  pinMode(BUZZER, OUTPUT);
  digitalWrite(BUZZER, LOW);
  dht.begin();
}

void loop() {
  delay(2000);

  float temperatura = dht.readTemperature();
  float humedad = dht.readHumidity();

  if (isnan(temperatura) || isnan(humedad)) {
    Serial.println("Error al leer el sensor");
    digitalWrite(BUZZER, LOW);
    return;
  }

  Serial.print("Temperatura: ");
  Serial.print(temperatura);
  Serial.println(" °C");

  Serial.print("Humedad: ");
  Serial.print(humedad);
  Serial.println(" %");

  if (temperatura >= TEMP_LIMITE) {
    Serial.println("ALERTA: Temperatura elevada");
    digitalWrite(BUZZER, HIGH);
  } else {
    Serial.println("Estado: Normal");
    digitalWrite(BUZZER, LOW);
  }

  Serial.println("--------------------");
}