#!/bin/bash

URL="https://drive.google.com/uc?export=download&id=1PHWBGuwDHw4ZEIICbgMTiEUrG8FmlJK2"
PATH_MAIN_PYTHON="ProyectoFUSO/generate_maps.py"
PATH_GOWALLA_FILES="DatasetsGowalla/DatasetsGowalla/"
PATH_FILTERED_GOWALLA_FILES="FilteredGowalla/"
PATH_OUTPUT_GOWALLA_FILES="ProyectoFUSO/templates/html_files/"
ARCHIVO_ZIP="DatasetsGowalla.zip"

echo "Preparando los datos..."

mkdir -p "DatasetsGowalla"
mkdir -p "$PATH_GOWALLA_FILES"
mkdir -p "$PATH_FILTERED_GOWALLA_FILES"
mkdir -p "$PATH_OUTPUT_GOWALLA_FILES"

# El ZIP ya está descargado en tu carpeta personal.
# Si necesitas descargarlo de nuevo, quita el # de la línea siguiente.
# wget --no-check-certificate "$URL" -O "$ARCHIVO_ZIP" || exit 1

unzip -o "$ARCHIVO_ZIP" -d "DatasetsGowalla/"

> ALL_LOCATIONS.txt

for fichero in "$PATH_GOWALLA_FILES"*.txt; do
    ciudad=$(basename "$fichero" .txt)

    cut -f3,4,5 "$fichero" >> ALL_LOCATIONS.txt
    cut -f1,2,5 "$fichero" > "${PATH_FILTERED_GOWALLA_FILES}${ciudad}Filtered.txt"
done

echo "Estadísticas con comandos de Linux:"

for fichero in "$PATH_GOWALLA_FILES"*.txt; do
    ciudad=$(basename "$fichero" .txt)

    usuarios=$(cut -f1 "$fichero" | sort -u | wc -l)
    lugares=$(cut -f5 "$fichero" | sort -u | wc -l)
    interacciones=$(sort -u "$fichero" | wc -l)
    julio=$(cut -f2 "$fichero" | grep -c '^2010-07')
    agosto=$(cut -f2 "$fichero" | grep -c '^2010-08')

    echo "Estadísticas para $ciudad:"
    echo "Usuarios distintos: $usuarios"
    echo "Lugares distintos: $lugares"
    echo "Interacciones distintas: $interacciones"
    echo "Check-ins de 2010-07: $julio"
    echo "Check-ins de 2010-08: $agosto"
done

echo "Estadísticas con Python:"

for fichero in "$PATH_GOWALLA_FILES"*.txt; do
    python3 estadisticas_arturo_gonzalo.py "$fichero"
done

echo "Generando mapas de las cuatro ciudades compatibles:"

for fichero in "$PATH_GOWALLA_FILES/ElPasoGowalla.txt" \
               "$PATH_GOWALLA_FILES/GlasgowGowalla.txt" \
               "$PATH_GOWALLA_FILES/ManchesterGowalla.txt" \
               "$PATH_GOWALLA_FILES/WashingtonDCGowalla.txt"; do

    ciudad=$(basename "$fichero" Gowalla.txt)

    ProyectoFUSO/venv/bin/python "$PATH_MAIN_PYTHON" \
        --input_file "$fichero" \
        --city_name "$ciudad" \
        --output_html "${PATH_OUTPUT_GOWALLA_FILES}${ciudad}GowallaMap"
done

echo "Buscando los cinco usuarios principales de esas ciudades:"

for fichero in "$PATH_FILTERED_GOWALLA_FILES/ElPasoGowallaFiltered.txt" \
               "$PATH_FILTERED_GOWALLA_FILES/GlasgowGowallaFiltered.txt" \
               "$PATH_FILTERED_GOWALLA_FILES/ManchesterGowallaFiltered.txt" \
               "$PATH_FILTERED_GOWALLA_FILES/WashingtonDCGowallaFiltered.txt"; do

    nombre=$(basename "$fichero" Filtered.txt)
    salida="${nombre}_top5.txt"

    python3 topn_selection_arturo_gonzalo.py \
        --input_file "$fichero" \
        --top 5 \
        --output_file "$salida"
done

echo "Generando mapas individuales:"

for fichero_top in ElPasoGowalla_top5.txt \
                   GlasgowGowalla_top5.txt \
                   ManchesterGowalla_top5.txt \
                   WashingtonDCGowalla_top5.txt; do

    nombre=$(basename "$fichero_top" _top5.txt)
    ciudad=${nombre%Gowalla}
    fichero_original="${PATH_GOWALLA_FILES}${nombre}.txt"

    while read usuario; do
        ProyectoFUSO/venv/bin/python ProyectoFUSO/generate_individual_maps.py \
            --user_id "$usuario" \
            --city_name "$ciudad" \
            --input_file "$fichero_original" \
            --output_html "${PATH_OUTPUT_GOWALLA_FILES}${ciudad}_${usuario}.html"
    done < "$fichero_top"
done

echo "Proceso terminado."
ProyectoFUSO/venv/bin/python ProyectoFUSO/main.py
