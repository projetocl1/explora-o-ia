"""Permite aos testes importar `comum` e os scripts de A-acompanhar."""
import os
import sys

RAIZ = os.path.dirname(os.path.abspath(__file__))
for pasta in (RAIZ, os.path.join(RAIZ, "A-acompanhar")):
    if pasta not in sys.path:
        sys.path.insert(0, pasta)
