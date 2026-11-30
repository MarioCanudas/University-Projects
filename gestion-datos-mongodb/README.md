# Gestión y Modelado de Datos — MongoDB

Ejercicios y proyecto de la materia **Gestión y Modelado de Datos**. El trabajo cubre modelado de documentos JSON, validación con JSON Schema, consultas y agregaciones en MongoDB, limpieza de datos y generación de reportes.

## Contenido

### Ejercicios de MongoDB

| Archivo | Descripción |
|---|---|
| `conectarse.py` | Conexión a MongoDB Atlas y a Azure Cosmos DB. |
| `demo.py` | Demostración de consultas, agregaciones, inserciones, actualizaciones y bajas sobre la colección de pólizas. |
| `ejercicio-03-09.ipynb` | Ejercicio de consultas y agregaciones. |
| `ejercicio-07-09.py` | Consultas del catálogo musical y generación del reporte PDF. |
| `ejercicio-10-09.ipynb` | Ejercicio de modelado y consultas. |
| `ejercicio-17-09.py` | Versión actualizada del ejercicio del catálogo musical. |
| `ejercicio-21-09.py` | Unión de usuarios y movimientos de MongoDB; exporta el JSON resultante. |
| `transformar_datos.py` | Homologación interactiva de reclamaciones. |

### Modelado y validación de datos

| Archivo | Descripción |
|---|---|
| `ejemplo.schema.json` | Esquema JSON de expedientes de tutores y pacientes. |
| `ejemplo.json` | Ejemplo de expediente que cumple el esquema. |
| `generar_datos.py` | Genera expedientes sintéticos y los valida contra el esquema. |
| `agregar_tutores_pacientes.py` | Agrega expedientes adicionales y revalida la base. |
| `base_proyecto.json` | Base de expedientes generada y validada. |

### Datos y salidas

`polizas.json`, `polizas_dataset.json`, `reclamaciones_sucias.json`, `catalogo_musica.json` y `usuarios_con_movimientos.json` son datos de trabajo. `reporte_musica.pdf` es el reporte generado por el ejercicio del catálogo.

## Configuración

Los scripts leen credenciales desde un archivo `.env` en esta carpeta. El archivo real no se incluye en el repositorio por seguridad. Copia `.env.example` a `.env` y completa tus propias credenciales:

```bash
cp .env.example .env
```

## Notas

- Se requieren `pymongo`, `python-dotenv`, `jsonschema`, `matplotlib` y `pandas`.
- `try-ocampo.py` estaba vacío en el material original y no se incluyó.
