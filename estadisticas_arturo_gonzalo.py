import sys

if len(sys.argv) != 2:
    print("Uso: python3 estadisticas_arturo_gonzalo.py fichero.txt")
    sys.exit(1)

fichero = sys.argv[1]

usuarios = set()
lugares = set()
interacciones = set()
julio = 0
agosto = 0

with open(fichero, "r", encoding="utf-8") as archivo:
    for linea in archivo:
        campos = linea.split("\t")

        if len(campos) >= 5:
            usuarios.add(campos[0])
            lugares.add(campos[4])

            if linea not in interacciones:
                interacciones.add(linea)

            fecha = campos[1].split("-")
            if len(fecha) >= 2:
                if fecha[0] == "2010" and fecha[1] == "07":
                    julio += 1
                elif fecha[0] == "2010" and fecha[1] == "08":
                    agosto += 1

print("Estadísticas para", fichero)
print("Usuarios distintos:", len(usuarios))
print("Lugares distintos:", len(lugares))
print("Interacciones distintas:", len(interacciones))
print("Check-ins de 2010-07:", julio)
print("Check-ins de 2010-08:", agosto)
