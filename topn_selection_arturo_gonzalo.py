import sys

if len(sys.argv) != 7:
    print("Uso: python3 topn_selection_arturo_gonzalo.py --input_file archivo --top numero --output_file salida")
    sys.exit(1)

input_file = sys.argv[2]
top = int(sys.argv[4])
output_file = sys.argv[6]

usuarios = []
visitas = []

with open(input_file, "r", encoding="utf-8") as archivo:
    for linea in archivo:
        campos = linea.split("\t")
        usuario = campos[0]

        if usuario in usuarios:
            posicion = usuarios.index(usuario)
            visitas[posicion] += 1
        else:
            usuarios.append(usuario)
            visitas.append(1)

resultados = []

for posicion in range(len(usuarios)):
    resultados.append(
        (-visitas[posicion], int(usuarios[posicion]), usuarios[posicion])
    )

resultados.sort()

with open(output_file, "w", encoding="utf-8") as salida:
    for posicion in range(min(top, len(resultados))):
        salida.write(resultados[posicion][2] + "\n")
