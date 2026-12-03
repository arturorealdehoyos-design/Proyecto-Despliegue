import os
import requests


URL_TRAIN = "http://127.0.0.1:5000/train"
URL_BASE = "http://127.0.0.1:5000"
CARPETA_SALIDA = "resultados_ejercicio4"

os.makedirs(CARPETA_SALIDA, exist_ok=True)

for numero in range(1, 10):
    train_size = "0." + str(numero)
    test_size = "0." + str(10 - numero)

    datos = {
        "dataset": "iris",
        "model": "RandomForest",
        "train_size": train_size,
        "test_size": test_size
    }

    print("Entrenamiento:", train_size, "Prueba:", test_size)
    respuesta = requests.post(URL_TRAIN, data=datos)

    if respuesta.status_code == 200:
        nombre_imagen = "irisTr" + train_size + "Tst" + test_size + ".png"
        url_imagen = URL_BASE + "/static/" + nombre_imagen
        respuesta_imagen = requests.get(url_imagen)

        if respuesta_imagen.status_code == 200:
            ruta_imagen = os.path.join(CARPETA_SALIDA, nombre_imagen)
            with open(ruta_imagen, "wb") as archivo:
                archivo.write(respuesta_imagen.content)
            print("Imagen guardada:", ruta_imagen)
        else:
            print("No se pudo descargar la imagen:", nombre_imagen)
    else:
        print("Error en la petición de entrenamiento:", respuesta.status_code)

print("Proceso terminado.")
