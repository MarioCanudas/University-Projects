"""Une usuarios y movimientos de MongoDB y envia el JSON resultante por correo."""

from __future__ import annotations

import json
import os
import smtplib
import sys
from email.message import EmailMessage
from pathlib import Path
from typing import Any

from bson import ObjectId
from dotenv import load_dotenv
from pymongo import MongoClient


NOMBRE_BASE = "optaGestionDeDatos"
COLECCION_USUARIOS = "EJERCICIO-USUARIO"
COLECCION_MOVIMIENTOS = "EJERCICIO-MOVIMIENTOS"
DESTINATARIO = "hgmonroyc@gmail.com"
ASUNTO_CORREO = "Usuarios con movimientos embebidos"
RUTA_SCRIPT = Path(__file__).resolve().parent
RUTA_SALIDA = RUTA_SCRIPT / "usuarios_con_movimientos.json"


def conectar() -> tuple[MongoClient, Any]:
	"""Conecta con MongoDB y verifica que las colecciones tengan documentos."""
	ruta_env = RUTA_SCRIPT / ".env"
	load_dotenv(ruta_env)
	uri = os.getenv("MONGODB_URI")
	if not uri:
		raise RuntimeError(f"No se encontro MONGODB_URI en {ruta_env}")

	cliente = MongoClient(uri, serverSelectionTimeoutMS=10000)
	cliente.admin.command("ping")
	base = cliente[NOMBRE_BASE]
	usuarios = base[COLECCION_USUARIOS]
	movimientos = base[COLECCION_MOVIMIENTOS]
	if usuarios.count_documents({}) == 0:
		cliente.close()
		raise RuntimeError(f"La coleccion {COLECCION_USUARIOS} esta vacia")
	if movimientos.count_documents({}) == 0:
		cliente.close()
		raise RuntimeError(f"La coleccion {COLECCION_MOVIMIENTOS} esta vacia")
	return cliente, usuarios


def combinar_colecciones(usuarios: Any) -> list[dict[str, Any]]:
	"""Agrega los movimientos correspondientes dentro de cada usuario."""
	pipeline = [
		{
			"$lookup": {
				"from": COLECCION_MOVIMIENTOS,
				"localField": "_id",
				"foreignField": "id_usuario",
				"as": "movimientos",
			}
		}
	]
	return list(usuarios.aggregate(pipeline))


def convertir_bson(valor: Any) -> Any:
	"""Convierte tipos BSON que no son serializables directamente a JSON."""
	if isinstance(valor, ObjectId):
		return str(valor)
	if hasattr(valor, "isoformat"):
		return valor.isoformat()
	if isinstance(valor, dict):
		return {str(clave): convertir_bson(dato) for clave, dato in valor.items()}
	if isinstance(valor, list):
		return [convertir_bson(dato) for dato in valor]
	return valor


def guardar_json(documentos: list[dict[str, Any]], ruta: Path) -> Path:
	"""Guarda los documentos unidos en un archivo JSON legible."""
	ruta.write_text(
		json.dumps(convertir_bson(documentos), ensure_ascii=False, indent=2),
		encoding="utf-8",
	)
	return ruta


def enviar_correo(ruta_json: Path, cantidad_usuarios: int) -> None:
	"""Envia el JSON como adjunto usando credenciales del archivo .env."""
	remitente = os.getenv("GMAIL_USER") or os.getenv("GMAIL_EMAIL")
	clave = os.getenv("GMAIL_KEY")
	if not remitente or not clave:
		raise RuntimeError("El .env debe contener GMAIL_USER (o GMAIL_EMAIL) y GMAIL_KEY")

	mensaje = EmailMessage()
	mensaje["Subject"] = ASUNTO_CORREO
	mensaje["From"] = remitente
	mensaje["To"] = DESTINATARIO
	mensaje.set_content(
		"Hola, profesor Héctor:\n\n"
		"Le envío adjunto el archivo JSON con los usuarios y sus movimientos "
		f"embebidos. El archivo contiene {cantidad_usuarios} usuario(s).\n\n"
		"Espero que el contenido sea correcto para la actividad.\n\n"
		"Saludos cordiales,\n"
		"Mario Canudas"
	)
	mensaje.add_attachment(
		ruta_json.read_bytes(),
		maintype="application",
		subtype="json",
		filename=ruta_json.name,
	)

	with smtplib.SMTP_SSL("smtp.gmail.com", 465) as servidor:
		servidor.login(remitente, clave)
		servidor.send_message(mensaje)


def main() -> None:
	cliente = None
	try:
		cliente, usuarios = conectar()
		documentos = combinar_colecciones(usuarios)
		ruta_json = guardar_json(documentos, RUTA_SALIDA)
		enviar_correo(ruta_json, len(documentos))
		print(f"JSON guardado: {ruta_json}")
		print(f"Correo enviado a: {DESTINATARIO}")
	except Exception as error:
		print(f"Error: {error}", file=sys.stderr)
		raise SystemExit(1) from error
	finally:
		if cliente is not None:
			cliente.close()


if __name__ == "__main__":
	main()
