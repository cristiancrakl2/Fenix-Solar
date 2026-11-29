
import serial
import requests
import json
import time

PUERTO = "COM9"
BAUDIOS = 9600
URL = "https://fenix-solar-production-16ec7e37.up.railway.app/api/mediciones"
SENSORES = (
    "temperatura",
    "humedad",
    "mq4_analogico",
    "mq4_digital",
    "gas_detectado",
    "fuego_analogico",
    "fuego_digital",
    "fuego_detectado",
)

print("Iniciando Fenix Solar...")

try:
    arduino = serial.Serial(PUERTO, BAUDIOS, timeout=3)
    time.sleep(2)

    print("Arduino conectado correctamente.")

    while True:
        linea = arduino.readline().decode(
            "utf-8", errors="ignore"
        ).strip()

        if not linea:
            continue

        try:
            datos = json.loads(linea)

            if not isinstance(datos, dict):
                print("Dato recibido no válido: se esperaba un objeto JSON.")
                continue

            if datos.get("error"):
                print("Error del sensor:", datos["error"])

            medicion = {
                "codigo": "FENIX-001",
            }
            medicion.update({
                campo: datos[campo]
                for campo in SENSORES
                if campo in datos
            })

            if not any(medicion.get(campo) is not None for campo in SENSORES):
                print("Lectura ignorada: no contiene valores de sensores.")
                continue

            respuesta = requests.post(
                URL,
                json=medicion,
                timeout=5
            )
            respuesta.raise_for_status()

            print("Temperatura:", medicion.get("temperatura"), "°C")
            print("Humedad:", medicion.get("humedad"), "%")
            print("MQ-4:", medicion.get("mq4_analogico"), "| Gas detectado:", medicion.get("gas_detectado"))
            print("Sensor IR:", medicion.get("fuego_analogico"), "| Fuego detectado:", medicion.get("fuego_detectado"))
            print("Respuesta Laravel:", respuesta.status_code)
            print("-----------------------------")

        except json.JSONDecodeError:
            print("Dato recibido no válido:", linea)

        except requests.HTTPError as error:
            respuesta = error.response
            estado = respuesta.status_code if respuesta is not None else "desconocido"
            print(f"Error Laravel HTTP {estado}:", error)
            if respuesta is not None and respuesta.text:
                print("Respuesta del servidor:", respuesta.text)
            if respuesta is not None and respuesta.status_code == 404:
                print("Verifica la ruta POST /api/mediciones y el dispositivo activo FENIX-001.")
                break

        except requests.RequestException as error:
            print("Error enviando a Laravel:", error)

except serial.SerialException as error:
    print("No se pudo conectar al Arduino:", error)

except KeyboardInterrupt:
    print("\nPrograma detenido.")

finally:
    if "arduino" in locals() and arduino.is_open:
        arduino.close()
        print(f"Puerto {PUERTO} cerrado.")
