"""Consultas MongoDB y reporte PDF del catalogo de musica."""

from __future__ import annotations

import os
import smtplib
import sys
import textwrap
from datetime import datetime
from email.message import EmailMessage
from pathlib import Path
from typing import Any

import matplotlib.pyplot as plt
from dotenv import load_dotenv
from matplotlib.backends.backend_pdf import PdfPages
from pymongo import MongoClient
from pymongo.collection import Collection


NOMBRE_BASE = "optaGestionDeDatos"
NOMBRE_COLECCION = "EJERCICIO-MUSICA"
DESTINATARIO = "hgmonroyc@gmail.com"
ASUNTO_CORREO = "Mario_Canudas"
RUTA_SCRIPT = Path(__file__).resolve().parent


def conectar() -> tuple[MongoClient, Collection]:
	"""Conecta con MongoDB usando MONGODB_URI del .env local."""
	load_dotenv(RUTA_SCRIPT / ".env")
	uri = os.getenv("MONGODB_URI")
	if not uri:
		raise RuntimeError(f"No se encontro MONGODB_URI en {RUTA_SCRIPT / '.env'}")

	cliente = MongoClient(uri, serverSelectionTimeoutMS=10000)
	cliente.admin.command("ping")
	coleccion = cliente[NOMBRE_BASE][NOMBRE_COLECCION]
	if coleccion.count_documents({}) == 0:
		cliente.close()
		raise RuntimeError(
			f"La coleccion {NOMBRE_BASE}.{NOMBRE_COLECCION} esta vacia. "
			"Carga catalogo_musica.json en MongoDB antes de ejecutar las consultas."
		)
	return cliente, coleccion


def _proyeccion() -> dict[str, int]:
	return {"_id": 0, "cancionId": 1, "titulo": 1, "genero": 1}


def _buscar(coleccion: Collection, filtro: dict[str, Any]) -> list[dict[str, Any]]:
	return list(coleccion.find(filtro, _proyeccion()))


def consulta_1_and_explicito(coleccion: Collection) -> list[dict[str, Any]]:
	"""Canciones con mas de 2 millones de reproducciones y mas de 200 segundos."""
	filtro = {
		"$and": [
			{"reproducciones": {"$gt": 2_000_000}},
			{"duracionSegundos": {"$gt": 200}},
		]
	}
	return _buscar(coleccion, filtro)


def consulta_2_or_via_in(coleccion: Collection) -> list[dict[str, Any]]:
	"""Canciones Pop o Rock que tambien estan disponibles."""
	filtro = {"genero": {"$in": ["Pop", "Rock"]}, "disponible": True}
	return _buscar(coleccion, filtro)


def consulta_3_nin(coleccion: Collection) -> list[dict[str, Any]]:
	"""Canciones cuyo genero no es Instrumental ni Clásica."""
	return _buscar(coleccion, {"genero": {"$nin": ["Instrumental", "Clásica"]}})


def consulta_4_elem_match(coleccion: Collection) -> list[dict[str, Any]]:
	"""Canciones con una resena que puntua alto y recomienda esa misma cancion."""
	filtro = {
		"resenas": {
			"$elemMatch": {"puntuacion": {"$gte": 8}, "recomienda": True}
		}
	}
	return _buscar(coleccion, filtro)


def consulta_5_dot_notation(coleccion: Collection) -> list[dict[str, Any]]:
	"""Canciones de artistas cuyo país es México."""
	return _buscar(coleccion, {"artista.pais": "México"})


def consulta_6_todo_junto(coleccion: Collection) -> list[dict[str, Any]]:
	"""Disponibles, con genero secundario indicado y artista anterior a 2015."""
	filtro = {
		"disponible": True,
		"generosSecundarios": {"$in": ["Bailable", "Fiesta"]},
		"artista.anioDebut": {"$lt": 2015},
	}
	return _buscar(coleccion, filtro)


def consulta_7_explain(coleccion: Collection) -> dict[str, Any]:
	"""Compara explain antes y despues de crear el indice de fecha."""
	filtro = {
		"fechaLanzamiento": {"$gte": "2022-01-01", "$lte": "2023-12-31"}
	}
	comando_explain = {
		"find": coleccion.name,
		"filter": filtro,
		"projection": _proyeccion(),
	}
	antes = coleccion.database.command(
		"explain", comando_explain, verbosity="executionStats"
	)
	nombre_indice = "idx_fechaLanzamiento"
	coleccion.create_index([("fechaLanzamiento", 1)], name=nombre_indice)
	despues = coleccion.database.command(
		"explain", comando_explain, verbosity="executionStats"
	)
	return {
		"filtro": filtro,
		"resultados": list(coleccion.find(filtro, _proyeccion())),
		"antes": antes,
		"despues": despues,
		"indice": nombre_indice,
	}


CONSULTAS = [
	("1. $and explicito", consulta_1_and_explicito),
	("2. $in y filtro adicional", consulta_2_or_via_in),
	("3. $nin", consulta_3_nin),
	("4. $elemMatch", consulta_4_elem_match),
	("5. Dot notation", consulta_5_dot_notation),
	("6. Filtro combinado", consulta_6_todo_junto),
]


OBJETIVOS = {
	"1. $and explicito": "Encontrar canciones con mas de 2,000,000 de reproducciones y una duracion mayor a 200 segundos.",
	"2. $in y filtro adicional": "Encontrar canciones de genero Pop o Rock que ademas esten disponibles.",
	"3. $nin": "Encontrar canciones cuyo genero no sea Instrumental ni Clásica.",
	"4. $elemMatch": "Encontrar canciones con una misma resena que tenga puntuacion minima de 8 y recomiende la cancion.",
	"5. Dot notation": "Encontrar canciones cuyo artista tenga como país México.",
	"6. Filtro combinado": "Encontrar canciones disponibles, con genero secundario Bailable o Fiesta, cuyo artista debuto antes de 2015.",
	"7. explain antes y despues": "Comparar el costo de buscar canciones lanzadas entre 2022-01-01 y 2023-12-31 antes y despues de crear un indice sobre fechaLanzamiento.",
}


def ejecutar_consultas(coleccion: Collection) -> dict[str, Any]:
	resultados: dict[str, Any] = {
		titulo: funcion(coleccion) for titulo, funcion in CONSULTAS
	}
	resultados["7. explain antes y despues"] = consulta_7_explain(coleccion)
	return resultados


def _texto_resultados(resultados: dict[str, Any]) -> list[str]:
	lineas = []
	for titulo, datos in resultados.items():
		lineas.extend([f"CONSULTA: {titulo}", "OBJETIVO:"])
		lineas.extend(textwrap.wrap(OBJETIVOS[titulo], width=92))
		lineas.append("RESULTADO:")

		if titulo.startswith("7."):
			explain = datos
			lineas.extend(
				[
					f"Canciones encontradas: {len(explain['resultados'])}",
					f"Indice creado: {explain['indice']}",
					"Antes del indice: "
					f"{explain['antes']['executionStats']['totalDocsExamined']} documento(s) examinados, "
					f"{explain['antes']['executionStats']['executionTimeMillis']} ms.",
					"Despues del indice: "
					f"{explain['despues']['executionStats']['totalDocsExamined']} documento(s) examinados, "
					f"{explain['despues']['executionStats']['executionTimeMillis']} ms.",
				]
			)
			if explain["resultados"]:
				lineas.append("Canciones que cumplen el rango de fechas:")
				lineas.extend(
					f"- {dato.get('cancionId', 'N/D')}: {dato.get('titulo', 'Sin titulo')}"
					for dato in explain["resultados"]
				)
			else:
				lineas.append("No se encontraron canciones en el rango indicado.")
		else:
			lineas.append(f"Canciones encontradas: {len(datos)}")
			if datos:
				lineas.extend(
					f"- {dato.get('cancionId', 'N/D')}: {dato.get('titulo', 'Sin titulo')} "
					f"(genero: {dato.get('genero', 'N/D')})"
					for dato in datos
				)
			else:
				lineas.append("No se encontraron canciones que cumplan este filtro.")
		lineas.append("")
	return lineas


def generar_pdf(resultados: dict[str, Any], ruta_pdf: Path) -> Path:
	"""Genera un reporte organizado por consulta, objetivo y resultado."""
	explicacion = (
		"Este reporte resume las consultas realizadas sobre la coleccion de musica. "
		"Cada seccion indica que se busco y que documentos fueron encontrados. "
		"La consulta 7 compara el rendimiento de la busqueda antes y despues del indice."
	)
	with PdfPages(ruta_pdf) as pdf:
		pagina = 1
		lineas = ["Reporte de consultas MongoDB - catalogo de musica", "", explicacion, ""]
		lineas.extend(_texto_resultados(resultados))
		for inicio in range(0, len(lineas), 42):
			figura = plt.figure(figsize=(8.27, 11.69))
			y = 0.95
			for linea in lineas[inicio : inicio + 42]:
				if not linea:
					y -= 0.012
					continue
				if linea.startswith("CONSULTA:"):
					peso = "bold"
					tamano = 11
					color = "#1f3a5f"
				elif linea in {"OBJETIVO:", "RESULTADO:"}:
					peso = "bold"
					tamano = 9
					color = "#333333"
				else:
					peso = "normal"
					tamano = 9
					color = "#333333"
				figura.text(
					0.08,
					y,
					linea,
					va="top",
					fontsize=tamano,
					fontweight=peso,
					color=color,
				)
				y -= 0.021
			figura.text(
				0.08,
				0.03,
				f"Pagina {pagina} | Generado: {datetime.now():%Y-%m-%d %H:%M}",
				fontsize=8,
			)
			pdf.savefig(figura)
			plt.close(figura)
			pagina += 1
	return ruta_pdf


def enviar_correo(ruta_pdf: Path) -> None:
	"""Envía el PDF mediante Gmail usando la clave de aplicación GMAIL_KEY."""
	load_dotenv(RUTA_SCRIPT / ".env")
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
		"Le envío adjunto el reporte en PDF con los resultados de la actividad.\n\n"
		"Saludos,\n"
		"Mario Canudas"
	)
	mensaje.add_attachment(ruta_pdf.read_bytes(), maintype="application", subtype="pdf", filename=ruta_pdf.name)

	with smtplib.SMTP_SSL("smtp.gmail.com", 465) as servidor:
		servidor.login(remitente, clave)
		servidor.send_message(mensaje)


def imprimir_resultado(titulo: str, datos: Any) -> None:
	print(f"\n{titulo}")
	if titulo.startswith("7."):
		print(f"Resultados: {len(datos['resultados'])}")
		for momento in ("antes", "despues"):
			stats = datos[momento]["executionStats"]
			print(
				f"{momento.title()}: totalDocsExamined={stats['totalDocsExamined']}, "
				f"executionTimeMillis={stats['executionTimeMillis']}"
			)
		return
	for cancion in datos:
		print(f"  {cancion['cancionId']}: {cancion['titulo']}")
	print(f"Total: {len(datos)}")


def menu(coleccion: Collection) -> None:
	while True:
		print("\n=== Consultas de musica ===")
		for numero, (titulo, _) in enumerate(CONSULTAS, 1):
			print(f"{numero}. {titulo}")
		print("7. Índice + explain()")
		print("8. Generar PDF y enviarlo por correo")
		print("0. Salir")
		opcion = input("Selecciona una opcion: ").strip()

		if opcion == "0":
			return
		if opcion in {str(numero) for numero in range(1, 7)}:
			titulo, funcion = CONSULTAS[int(opcion) - 1]
			imprimir_resultado(titulo, funcion(coleccion))
		elif opcion == "7":
			imprimir_resultado("7. explain antes y despues", consulta_7_explain(coleccion))
		elif opcion == "8":
			resultados = ejecutar_consultas(coleccion)
			ruta_pdf = generar_pdf(resultados, RUTA_SCRIPT / "reporte_musica.pdf")
			enviar_correo(ruta_pdf)
			print(f"Reporte generado y enviado: {ruta_pdf}")
		else:
			print("Opcion no valida.")


def main() -> None:
	cliente = None
	try:
		cliente, coleccion = conectar()
		print(f"Conectado a {NOMBRE_BASE}.{NOMBRE_COLECCION}")
		menu(coleccion)
	except Exception as error:
		print(f"Error: {error}", file=sys.stderr)
		raise SystemExit(1) from error
	finally:
		if cliente is not None:
			cliente.close()


if __name__ == "__main__":
	main()
