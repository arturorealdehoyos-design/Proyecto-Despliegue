#!/bin/bash
for paquete in python3 python3-dev git nano sudo unzip gcc g++ musl-dev linux-headers wget curl htop; do
	if apk list --installed | grep -q "$paquete-"; then
		echo "$paquete ya instalado: no se instala."
	else
		echo "Instalando $paquete"
		apk add "$paquete"
	fi
done
apk add libc-dev

