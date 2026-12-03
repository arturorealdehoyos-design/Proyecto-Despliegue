#!/bin/bash
git clone https://github.com/pablosanchezp/ProyectoFUSO.git
cd ProyectoFUSO
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python main.py
