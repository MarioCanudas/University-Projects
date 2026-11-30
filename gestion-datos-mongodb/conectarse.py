import sys
import subprocess

# ============================================================
# CONFIGURACIÓN: activa o desactiva cada conexión aquí
# ============================================================
CONECTAR_MONGODB = True
CONECTAR_COSMOS = False


def instalar_si_falta(paquete, nombre_import=None):
    nombre_import = nombre_import or paquete
    try:
        __import__(nombre_import)
    except ModuleNotFoundError:
        print(f"{paquete} no está instalado. Instalando...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", paquete])


def conectar_mongodb():
    """Conexión independiente a MongoDB Atlas. No depende de Cosmos DB."""
    instalar_si_falta("pymongo")
    instalar_si_falta("python-dotenv", "dotenv")

    import os
    from pymongo import MongoClient
    from dotenv import load_dotenv

    load_dotenv(dotenv_path=r".env")
    uri = os.getenv("MONGODB_URI")

    if not uri:
        print("⚠️  No se encontró MONGODB_URI en el archivo .env")
        return

    try:
        client = MongoClient(uri)
        client.admin.command("ping")
        print("✅ Conexión exitosa a MongoDB Atlas")

        db = client["optaGestionDeDatos"]
        coleccion = db["polizas"]
        print("   Total de pólizas:", coleccion.count_documents({}))
        print("   Ejemplo:", coleccion.find_one())
    except Exception as e:
        print("❌ Error de conexión a MongoDB Atlas:", e)


def conectar_cosmos():
    """Conexión independiente a Azure Cosmos DB. No depende de MongoDB."""
    instalar_si_falta("azure-cosmos", "azure.cosmos")
    instalar_si_falta("python-dotenv", "dotenv")

    import os
    from azure.cosmos import CosmosClient
    from dotenv import load_dotenv

    load_dotenv(dotenv_path=r"C:\Users\T460S\Desktop\DATOS\atlas-credentials.env")
    cosmos_conn_string = os.getenv("COSMOS_CONNECTION_STRING")

    if not cosmos_conn_string:
        print("⚠️  No se encontró COSMOS_CONNECTION_STRING en el archivo .env")
        return

    try:
        partes = dict(p.split("=", 1) for p in cosmos_conn_string.strip(";").split(";"))
        endpoint = partes["AccountEndpoint"]
        key = partes["AccountKey"]

        cosmos_client = CosmosClient(endpoint, credential=key)
        lista_bases = list(cosmos_client.list_databases())
        print("✅ Conexión exitosa a Azure Cosmos DB")
        print("   Bases de datos encontradas:", [db["id"] for db in lista_bases])
    except Exception as e:
        print("❌ Error de conexión a Azure Cosmos DB:", e)


# ============================================================
# EJECUCIÓN: cada conexión corre de forma independiente
# ============================================================
if CONECTAR_MONGODB:
    print("\n--- MongoDB Atlas ---")
    conectar_mongodb()

if CONECTAR_COSMOS:
    print("\n--- Azure Cosmos DB ---")
    conectar_cosmos()