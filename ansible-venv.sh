#!/bin/sh

SRCDIR="$(dirname "$0")"
ENVDIR="${SRCDIR}/venv"

python3 -m venv "${ENVDIR}"

. "${ENVDIR}/bin/activate"

pip install --upgrade pip
pip install -r requirements.txt

echo " "
echo "Environment created, run: "
echo " "
echo " source venv/bin/activate"
echo " "
echo "to start using it."
