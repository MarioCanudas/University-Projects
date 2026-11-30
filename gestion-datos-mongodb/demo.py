"""
============================================================
DEMO: Aplicaciones reales de MongoDB con Python
Optativa - Gestión de Datos - UADY
============================================================
Usa la colección de pólizas ya cargada en Atlas para mostrar:
  1. Consultas (find, filtros, proyecciones)
  2. Agregaciones (group, sum, avg, count)
  3. Inserts (alta de nueva póliza)
  4. Updates (renovación, cambio de estado)
  5. Deletes (baja de póliza)

Requisitos:
  pip install pymongo python-dotenv --break-system-packages

Antes de correr, crea un archivo atlas-credentials.env en la
misma carpeta que este script, con una línea:
  MONGODB_URI=mongodb+srv://usuario:password@cluster0.xxxxx.mongodb.net/
============================================================
"""

import os
import sys
from datetime import datetime, timedelta

from dotenv import load_dotenv
from pymongo import MongoClient

# ------------------------------------------------------------
# CONFIGURACIÓN: ajusta estos tres valores a tu caso
# ------------------------------------------------------------
NOMBRE_BASE = "optaGestionDeDatos"
NOMBRE_COLECCION = "polizas"

# Busca el .env junto a este script (más portable que una ruta fija)
ruta_script = os.path.dirname(os.path.abspath(__file__))
load_dotenv(dotenv_path=os.path.join(ruta_script, ".env"))


def conectar():
    uri = os.getenv("MONGODB_URI")
    if not uri:
        print("⚠️  No se encontró MONGODB_URI en .env")
        sys.exit(1)
    client = MongoClient(uri)
    client.admin.command("ping")
    db = client[NOMBRE_BASE]
    return db[NOMBRE_COLECCION]


# ------------------------------------------------------------
# 1. CONSULTAS (READ)
# ------------------------------------------------------------

def listar_por_tipo_seguro(coleccion, tipo):
    """Muestra las pólizas de un tipo de seguro específico (ej. 'Auto', 'Vida')."""
    filtro = {"tipo_seguro": tipo}
    # Proyección: solo traemos los campos que nos interesan mostrar
    proyeccion = {"_id": 0, "numero_poliza": 1, "aseguradora": 1,
                  "suma_asegurada": 1, "estado": 1}

    resultados = coleccion.find(filtro, proyeccion)
    print(f"\n📋 Pólizas de tipo '{tipo}':")
    contador = 0
    for poliza in resultados:
        print(f"   {poliza}")
        contador += 1
    print(f"   Total encontradas: {contador}")


def buscar_por_numero(coleccion, numero_poliza):
    """Busca una póliza específica por su número."""
    poliza = coleccion.find_one({"numero_poliza": numero_poliza})
    if poliza:
        print(f"\n🔎 Póliza encontrada:")
        for clave, valor in poliza.items():
            print(f"   {clave}: {valor}")
    else:
        print(f"\n⚠️  No se encontró la póliza {numero_poliza}")


def polizas_vencidas(coleccion):
    """Lista pólizas cuyo estado es 'Vencida'."""
    resultados = coleccion.find(
        {"estado": "Vencida"},
        {"_id": 0, "numero_poliza": 1, "titular.nombre": 1, "agente_asignado": 1}
    )
    print("\n⏰ Pólizas vencidas:")
    for poliza in resultados:
        print(f"   {poliza}")


# ------------------------------------------------------------
# 2. AGREGACIONES (análisis agregado, no solo lectura simple)
# ------------------------------------------------------------

def reporte_por_aseguradora(coleccion):
    """Cuenta pólizas y suma el monto asegurado, agrupado por aseguradora."""
    pipeline = [
        {"$group": {
            "_id": "$aseguradora",
            "total_polizas": {"$sum": 1},
            "suma_asegurada_total": {"$sum": "$suma_asegurada"},
            "prima_promedio": {"$avg": "$prima.monto"}
        }},
        {"$sort": {"total_polizas": -1}}
    ]
    print("\n📊 Reporte por aseguradora:")
    for fila in coleccion.aggregate(pipeline):
        aseguradora = fila["_id"]
        prima_prom = fila["prima_promedio"]
        prima_texto = f"${prima_prom:,.2f}" if prima_prom is not None else "N/D"
        print(f"   {aseguradora}: {fila['total_polizas']} pólizas | "
              f"suma asegurada total: ${fila['suma_asegurada_total']:,.2f} | "
              f"prima promedio: {prima_texto}")


def reporte_por_agente(coleccion):
    """Muestra cuántas pólizas y cuántos siniestros maneja cada agente."""
    pipeline = [
        {"$group": {
            "_id": "$agente_asignado",
            "polizas_asignadas": {"$sum": 1},
            "siniestros_totales": {"$sum": "$siniestros_reportados"}
        }},
        {"$sort": {"polizas_asignadas": -1}}
    ]
    print("\n👤 Carga de trabajo por agente:")
    for fila in coleccion.aggregate(pipeline):
        print(f"   {fila['_id']}: {fila['polizas_asignadas']} pólizas, "
              f"{fila['siniestros_totales']} siniestros reportados")


# ------------------------------------------------------------
# 3. INSERTS (CREATE) — alta de una nueva póliza
# ------------------------------------------------------------

def alta_nueva_poliza(coleccion):
    """Pide cada dato al usuario por teclado y da de alta la póliza (alta real, no simulada)."""
    print("\n📝 Alta de nueva póliza — captura los datos:")

    numero_poliza = input("   Número de póliza (ej. POL-2026-500001): ").strip()
    tipo_seguro = input("   Tipo de seguro (Auto/Vida/Hogar/...): ").strip()
    aseguradora = input("   Aseguradora: ").strip()
    nombre_titular = input("   Nombre del titular: ").strip()
    correo_titular = input("   Correo del titular: ").strip()

    while True:
        try:
            prima_monto = float(input("   Monto de la prima (número, ej. 5000): ").strip())
            break
        except ValueError:
            print("   ⚠️  Escribe solo el número, sin signos ni comas.")

    while True:
        try:
            suma_asegurada = float(input("   Suma asegurada (número, ej. 250000): ").strip())
            break
        except ValueError:
            print("   ⚠️  Escribe solo el número, sin signos ni comas.")

    while True:
        try:
            deducible_pct = int(input("   Deducible % (ej. 10): ").strip())
            break
        except ValueError:
            print("   ⚠️  Escribe solo un número entero.")

    coberturas_texto = input("   Coberturas separadas por coma (ej. Robo, Daños): ").strip()
    coberturas = [c.strip() for c in coberturas_texto.split(",") if c.strip()]

    agente_asignado = input("   Agente asignado: ").strip()

    respuesta_renovacion = input("   ¿Renovación automática? (s/n): ").strip().lower()
    renovacion_automatica = respuesta_renovacion == "s"

    nueva_poliza = {
        "numero_poliza": numero_poliza,
        "tipo_seguro": tipo_seguro,
        "aseguradora": aseguradora,
        "titular": {
            "nombre": nombre_titular,
            "correo": correo_titular
        },
        "vigencia": {
            "inicio": datetime.now().isoformat(),
            "fin": (datetime.now() + timedelta(days=365)).isoformat(),
        },
        "prima": {"monto": prima_monto, "moneda": "MXN"},
        "suma_asegurada": suma_asegurada,
        "coberturas": coberturas,
        "deducible_pct": deducible_pct,
        "estado": "Vigente",
        "agente_asignado": agente_asignado,
        "siniestros_reportados": 0,
        "renovacion_automatica": renovacion_automatica,
        "fecha_creacion_registro": datetime.now().isoformat()
    }

    print("\n📋 Resumen antes de guardar:")
    for clave, valor in nueva_poliza.items():
        print(f"   {clave}: {valor}")

    confirmar = input("\n¿Guardar esta póliza en la base de datos? (s/n): ").strip().lower()
    if confirmar != "s":
        print("   Cancelado, no se guardó nada.")
        return

    resultado = coleccion.insert_one(nueva_poliza)
    print(f"\n✅ Póliza insertada con _id: {resultado.inserted_id}")
    print(f"   numero_poliza: {nueva_poliza['numero_poliza']}")


# ------------------------------------------------------------
# 4. UPDATES — renovar una póliza / cambiar estado
# ------------------------------------------------------------

def renovar_poliza(coleccion, numero_poliza):
    """Cambia el estado a 'Vigente' y extiende la vigencia un año."""
    nueva_fecha_fin = (datetime.now() + timedelta(days=365)).isoformat()
    resultado = coleccion.update_one(
        {"numero_poliza": numero_poliza},
        {"$set": {
            "estado": "Vigente",
            "vigencia.fin": nueva_fecha_fin
        }}
    )
    if resultado.matched_count == 0:
        print(f"\n⚠️  No se encontró la póliza {numero_poliza}")
    else:
        print(f"\n♻️  Póliza {numero_poliza} renovada. "
              f"Documentos modificados: {resultado.modified_count}")


# ------------------------------------------------------------
# 5. DELETES — dar de baja una póliza
# ------------------------------------------------------------

def dar_de_baja(coleccion, numero_poliza):
    """Elimina una póliza por su número (usar con cuidado)."""
    resultado = coleccion.delete_one({"numero_poliza": numero_poliza})
    if resultado.deleted_count == 0:
        print(f"\n⚠️  No se encontró la póliza {numero_poliza} para eliminar")
    else:
        print(f"\n🗑️  Póliza {numero_poliza} eliminada.")


# ------------------------------------------------------------
# MENÚ INTERACTIVO PARA LA DEMO EN CLASE
# ------------------------------------------------------------

def menu():
    coleccion = conectar()
    print(f"\n✅ Conectado a {NOMBRE_BASE}.{NOMBRE_COLECCION}")
    print(f"   Total de documentos: {coleccion.count_documents({})}")

    opciones = {
        "1": ("Listar pólizas por tipo de seguro",
              lambda: listar_por_tipo_seguro(coleccion, input("   Tipo (Auto/Vida/...): "))),
        "2": ("Buscar póliza por número",
              lambda: buscar_por_numero(coleccion, input("   Número de póliza: "))),
        "3": ("Ver pólizas vencidas",
              lambda: polizas_vencidas(coleccion)),
        "4": ("Reporte por aseguradora (agregación)",
              lambda: reporte_por_aseguradora(coleccion)),
        "5": ("Reporte por agente (agregación)",
              lambda: reporte_por_agente(coleccion)),
        "6": ("Alta de nueva póliza (insert)",
              lambda: alta_nueva_poliza(coleccion)),
        "7": ("Renovar una póliza (update)",
              lambda: renovar_poliza(coleccion, input("   Número de póliza a renovar: "))),
        "8": ("Dar de baja una póliza (delete)",
              lambda: dar_de_baja(coleccion, input("   Número de póliza a eliminar: "))),
        "0": ("Salir", None),
    }

    while True:
        print("\n" + "=" * 50)
        print("DEMO MONGODB - Sistema de pólizas")
        print("=" * 50)
        for clave, (descripcion, _) in opciones.items():
            print(f"  {clave}. {descripcion}")

        eleccion = input("\nElige una opción: ").strip()
        if eleccion == "0":
            print("Hasta luego 👋")
            break
        if eleccion in opciones:
            opciones[eleccion][1]()
        else:
            print("⚠️  Opción no válida")


if __name__ == "__main__":
    menu()