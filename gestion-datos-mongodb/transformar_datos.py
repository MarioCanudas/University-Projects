"""Homologa las reclamaciones de MongoDB mediante confirmación interactiva."""

import os
import re
import sys
import unicodedata
from datetime import date, datetime
from decimal import Decimal, InvalidOperation
from enum import Enum
from pathlib import Path

from dotenv import load_dotenv
from pymongo import MongoClient
from pymongo.collection import Collection
from pymongo.errors import PyMongoError
from bson.decimal128 import Decimal128


NOMBRE_CLUSTER = "Cluster0"
NOMBRE_BASE = "optaGestionDeDatos"
NOMBRE_COLECCION = "EJERCICIO"
NOMBRE_COLECCION_FINAL = "EJERCICIO_FINAL"
PATRON_RECLAMACION = re.compile(r"^[A-Z]{3}-\d{4}-\d{4}$")


class Diagnostico(str, Enum):
	ASMA = "Asma"
	DIABETES_TIPO_2 = "Diabetes tipo 2"
	HIPERTENSION = "Hipertensión"
	GASTRITIS = "Gastritis"
	MIGRANA = "Migraña"


class Hospital(str, Enum):
	STAR_MEDICA_MERIDA = "Star Médica Mérida"
	HOSPITAL_FARO_DEL_MAYAB = "Hospital Faro del Mayab"
	CLINICA_MERIDA_CENTRO = "Clínica Mérida Centro"


def clave_normalizada(valor: str) -> str:
	"""Compara texto sin distinguir mayúsculas, acentos ni espacios extra."""
	texto = " ".join(str(valor).strip().split()).casefold()
	return "".join(
		caracter
		for caracter in unicodedata.normalize("NFD", texto)
		if unicodedata.category(caracter) != "Mn"
	)


def homologar_diagnostico(valor: object) -> str:
	equivalencias = {clave_normalizada(item.value): item.value for item in Diagnostico}
	clave = clave_normalizada(str(valor))
	if clave not in equivalencias:
		raise ValueError(f"Diagnóstico no contemplado: {valor!r}")
	return equivalencias[clave]


def homologar_hospital(valor: object) -> str | None:
	if valor is None or not str(valor).strip():
		return None
	equivalencias = {clave_normalizada(item.value): item.value for item in Hospital}
	clave = clave_normalizada(str(valor))
	if clave not in equivalencias:
		raise ValueError(f"Hospital no contemplado: {valor!r}")
	return equivalencias[clave]


def homologar_monto(valor: object) -> Decimal128:
	texto = str(valor).strip().upper().replace("MXN", "")
	texto = texto.replace("$", "").replace(",", "").strip()
	try:
		return Decimal128(Decimal(texto))
	except (InvalidOperation, ValueError) as error:
		raise ValueError(f"Monto no válido: {valor!r}") from error


def homologar_fecha(valor: object) -> str:
	if isinstance(valor, (datetime, date)):
		return valor.strftime("%Y-%m-%d")

	texto = str(valor).strip()
	formatos = ("%Y-%m-%d", "%d/%m/%Y", "%Y-%m-%dT%H:%M:%S")
	for formato in formatos:
		try:
			return datetime.strptime(texto, formato).strftime("%Y-%m-%d")
		except ValueError:
			continue
	raise ValueError(f"Fecha no válida: {valor!r}")


def homologar_reclamacion(reclamacion: dict) -> dict:
	reclamacion_id = str(reclamacion.get("reclamacionId", "")).strip().upper()
	if not PATRON_RECLAMACION.fullmatch(reclamacion_id):
		raise ValueError(f"reclamacionId no válido: {reclamacion_id!r}")

	asegurado = " ".join(str(reclamacion.get("asegurado", "")).strip().split())
	if not asegurado:
		raise ValueError("El campo asegurado no puede estar vacío")

	return {
		"reclamacionId": reclamacion_id,
		"asegurado": asegurado.title(),
		"diagnostico": homologar_diagnostico(reclamacion.get("diagnostico")),
		"hospital": homologar_hospital(reclamacion.get("hospital")),
		"monto": homologar_monto(reclamacion.get("monto")),
		"fecha": homologar_fecha(reclamacion.get("fecha")),
	}


def conectar() -> tuple[MongoClient, Collection, Collection]:
	ruta_env = Path(__file__).resolve().with_name(".env")
	load_dotenv(ruta_env)
	uri = os.getenv("MONGODB_URI")
	if not uri:
		raise RuntimeError(f"No se encontró MONGODB_URI en {ruta_env}")

	cliente = MongoClient(uri, serverSelectionTimeoutMS=10000)
	cliente.admin.command("ping")
	db = cliente[NOMBRE_BASE]
	coleccion = db[NOMBRE_COLECCION]
	coleccion_final = db[NOMBRE_COLECCION_FINAL]
	print(f"Conectado a {NOMBRE_CLUSTER} -> {NOMBRE_BASE}.{NOMBRE_COLECCION}")
	print(f"Los datos limpios se guardarán en {NOMBRE_BASE}.{NOMBRE_COLECCION_FINAL}")
	return cliente, coleccion, coleccion_final


def valor_visible(valor: object) -> object:
	if isinstance(valor, Decimal128):
		return str(valor.to_decimal())
	if isinstance(valor, (datetime, date)):
		return valor.isoformat()
	return valor


def mostrar_reclamacion(titulo: str, reclamacion: dict) -> None:
	print(f"\n{titulo}")
	for campo in ("reclamacionId", "asegurado", "diagnostico", "hospital", "monto", "fecha"):
		print(f"  {campo}: {valor_visible(reclamacion.get(campo))}")


def confirmar(mensaje: str) -> bool:
	while True:
		respuesta = input(f"{mensaje} [s/n]: ").strip().casefold()
		if respuesta in {"s", "si", "sí"}:
			return True
		if respuesta in {"n", "no"}:
			return False
		print("Responde con s o n.")


def preparar_cambios(coleccion: Collection) -> list[dict]:
	cambios = []
	reclamaciones = list(coleccion.find({}))
	if not reclamaciones:
		print("La colección no contiene documentos.")
		return cambios

	print(f"Se revisarán {len(reclamaciones)} reclamaciones.")
	for reclamacion in reclamaciones:
		propuesta = homologar_reclamacion(reclamacion)
		mostrar_reclamacion("Antes:", reclamacion)
		mostrar_reclamacion("Propuesta:", propuesta)
		if confirmar("¿Aprobar esta reclamación?"):
			cambios.append(propuesta)
		else:
			print("  Se omitirá este documento.")
	return cambios


def aplicar_cambios(coleccion_final: Collection, cambios: list[dict]) -> None:
	ids = [reclamacion["reclamacionId"] for reclamacion in cambios]
	existentes = set(
		coleccion_final.distinct("reclamacionId", {"reclamacionId": {"$in": ids}})
	)
	if existentes:
		raise RuntimeError(
			"EJERCICIO_FINAL ya contiene estas reclamaciones: "
			+ ", ".join(sorted(existentes))
		)

	resultado = coleccion_final.insert_many(cambios, ordered=True)
	if len(resultado.inserted_ids) != len(cambios):
		raise RuntimeError("No se insertaron todas las reclamaciones aprobadas")
	print(
		f"Se agregaron {len(resultado.inserted_ids)} reclamaciones limpias a "
		f"{NOMBRE_COLECCION_FINAL}."
	)


def main() -> None:
	cliente = None
	try:
		cliente, coleccion, coleccion_final = conectar()
		cambios = preparar_cambios(coleccion)
		if not cambios:
			print("No hay cambios aprobados. No se modificó la base de datos.")
			return
		print(f"\nSe aprobaron {len(cambios)} cambios para guardar.")
		if confirmar(f"¿Confirmas insertar todos los cambios en {NOMBRE_COLECCION_FINAL}?"):
			aplicar_cambios(coleccion_final, cambios)
		else:
			print("Operación cancelada. No se modificó la base de datos.")
	except (PyMongoError, ValueError, RuntimeError) as error:
		print(f"Error: {error}", file=sys.stderr)
		sys.exit(1)
	finally:
		if cliente is not None:
			cliente.close()


if __name__ == "__main__":
	main()
