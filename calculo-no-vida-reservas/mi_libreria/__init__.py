"""Compatibilidad local para ejecutar los notebooks del proyecto.

Este paquete reproduce las funciones de ``mi_libreria.exploratory`` que usa
el notebook. No pretende sustituir a la librería original: solo permite
ejecutar el código incluido en este repositorio sin depender de un paquete
privado externo.
"""

from . import exploratory

__all__ = ["exploratory"]
