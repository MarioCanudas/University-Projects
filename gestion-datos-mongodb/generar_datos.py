"""Genera ~100 expedientes (tutores con pacientes) que cumplen ejemplo.schema.json y los valida."""
import json
import random
import datetime
from jsonschema import Draft202012Validator, FormatChecker

random.seed(42)

NOMBRES_MASCULINOS = [
    "Luis", "Carlos", "Jorge", "Miguel", "Andrés", "Diego", "Fernando", "Ricardo",
    "Arturo", "Emiliano", "Rodrigo", "Hugo", "Santiago", "Gabriel", "Óscar", "Raúl",
    "Bruno", "Iván", "Adrián", "Marco", "Felipe", "Tomás", "Javier", "Pablo",
]
NOMBRES_FEMENINOS = [
    "María", "Ana", "Lucía", "Sofía", "Elena", "Carmen", "Valeria", "Camila",
    "Isabel", "Laura", "Daniela", "Paula", "Renata", "Julieta", "Marta", "Claudia",
    "Fernanda", "Rosa", "Silvia", "Alejandra", "Montserrat", "Ximena", "Regina", "Irene",
]
APELLIDOS = [
    "García", "Hernández", "López", "Martínez", "Pérez", "Gómez", "Sánchez", "Romero",
    "Torres", "Ramírez", "Flores", "Vargas", "Castro", "Ruiz", "Molina", "Ortiz",
    "Navarro", "Moreno", "Jiménez", "Díaz", "Cruz", "Mendoza", "Aguilar", "Ríos",
]
PADECIMIENTOS = [
    "Infección respiratoria aguda", "Gastroenteritis", "Dermatitis alérgica",
    "Otitis media", "Faringitis estreptocócica", "Conjuntivitis", "Rinitis alérgica",
    "Asma leve", "Anemia ferropénica", "Cefalea tensional", "Esguince de tobillo",
    "Gastritis", "Amigdalitis", "Varicela", "Deshidratación leve",
    "Infección del tracto urinario", "Bronquitis", "Lumbalgia",
]
DIAGNOSTICOS = [
    "Infección viral leve, resolución esperada en 7 días",
    "Reacción alérgica controlada con antihistamínicos",
    "Proceso infeccioso bacteriano, requiere antibiótico",
    "Cuadro autolimitado, sin complicaciones",
    "Inflamación local con buena evolución",
    "Alergia estacional, sin riesgo respiratorio",
    "Enfermedad leve en fase inicial",
    "Alteración gastrointestinal leve por dieta",
    "Evolución favorable, control en 2 semanas",
    "Sin hallazgos patológicos de gravedad",
]
MEDICAMENTOS = [
    "Paracetamol 500 mg", "Ibuprofeno 400 mg", "Amoxicilina 500 mg",
    "Loratadina 10 mg", "Omeprazol 20 mg", "Azitromicina 250 mg",
    "Prednisona 5 mg", " Cetirizina 10 mg", "Metronidazol 500 mg",
    "Salbutamol inhalador", "Suspensión pediátrica de paracetamol",
    "Suero oral de rehidratación", "Diclofenaco gel 1%",
]
TIPOS_CIRUGIA = [
    "Apendicectomía", "Hernioplastia inguinal", "Cirugía de cataratas",
    "Adenoidectomía", "Colecistectomía laparoscópica", "Cirugía de rodilla (artroscopia)",
    "Extracción de muelas del juicio", "Resección de quiste", "Tonsilectomía",
]
ANESTESIOLOGOS = [
    "Dr. Ernesto Salinas", "Dra. Patricia Miranda", "Dr. Héctor Villalba",
    "Dra. Nieves Carranza", "Dr. Gustavo Peñaloza",
]
NOTAS = [
    "Paciente refirió mejoría en la consulta de seguimiento.",
    "Se recomienda mantener reposo relativo durante 48 horas.",
    "Continuar tratamiento hasta finalizar la pauta completa.",
    "Control de signos vitales dentro de parámetros normales.",
    "Se solicitó estudios de laboratorio complementarios.",
    "Paciente acude acompañado de su tutor.",
    "No se observaron efectos adversos al medicamento.",
]
FORMAS_PAGO = ["efectivo", "tarjeta", "transferencia"]
RANGO_FECHA_MIN = datetime.date(2023, 1, 1)
RANGO_FECHA_MAX = datetime.date(2026, 10, 15)

DIAS_MES = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

def fecha_aleatoria(inicio, fin):
    delta = (fin - inicio).days
    return inicio + datetime.timedelta(days=random.randint(0, max(delta, 0)))

def fecha_aleatoria_2020_2026():
    anio = random.randint(2020, 2026)
    mes = random.randint(1, 12)
    dia = random.randint(1, DIAS_MES[mes - 1])
    return datetime.date(anio, mes, dia)

def calcular_edad(fecha_nac, hoy=None):
    hoy = hoy or datetime.date(2026, 10, 29)
    return hoy.year - fecha_nac.year - ((hoy.month, hoy.day) < (fecha_nac.month, fecha_nac.day))

def hacer_pago():
    forma = random.choice(FORMAS_PAGO)
    pago = {
        "cantidad": round(random.uniform(150, 9500), 2),
        "forma_pago": forma,
    }
    if random.random() < 0.6:
        pago["factura"] = random.random() < 0.5
    r = random.random()
    if r < 0.4:
        pago["descuento"] = random.choice([0, 5, 10, 15, 20])
    elif r < 0.7:
        pago["descuento"] = None
    return pago

def hacer_consulta(fecha_nac, hoy=None):
    hoy = hoy or datetime.date(2026, 10, 29)
    fecha_consulta = fecha_aleatoria(max(fecha_nac, RANGO_FECHA_MIN), min(hoy, RANGO_FECHA_MAX))
    consulta = {
        "fecha": fecha_consulta.isoformat(),
        "padecimientos": random.sample(PADECIMIENTOS, random.randint(1, 3)),
        "diagnostico": random.choice(DIAGNOSTICOS),
        "medicamentos_recetados": random.sample(MEDICAMENTOS, random.randint(0, 3)),
    }
    if random.random() < 0.5:
        consulta["notas"] = random.choice(NOTAS)
    consulta["pago"] = hacer_pago()
    return consulta

def hacer_cirugia(id_cirugia, fecha_nac):
    fecha_cirugia = fecha_aleatoria(max(fecha_nac, RANGO_FECHA_MIN), RANGO_FECHA_MAX)
    con_anestesia = random.choice([True, True, True, False])
    cirugia = {
        "id_cirugia": id_cirugia,
        "fecha": fecha_cirugia.isoformat(),
        "tipo": random.choice(TIPOS_CIRUGIA),
        "anestesia": con_anestesia,
    }
    if con_anestesia and random.random() < 0.5:
        cirugia["anestesiologo"] = random.choice(ANESTESIOLOGOS)
    else:
        cirugia["anestesiologo"] = None
    if random.random() < 0.4:
        cirugia["notas"] = random.choice(NOTAS)
    cirugia["pago"] = hacer_pago()
    return cirugia

def hacer_paciente(id_paciente, hoy=None):
    hoy = hoy or datetime.date(2026, 10, 29)
    genero = random.choice(["M", "F"])
    nombres = NOMBRES_MASCULINOS if genero == "M" else NOMBRES_FEMENINOS
    nombre = f"{random.choice(nombres)} {random.choice(APELLIDOS)} {random.choice(APELLIDOS)}"
    fecha_nac = fecha_aleatoria_2020_2026()
    if fecha_nac > hoy:
        fecha_nac = fecha_aleatoria(datetime.date(2020, 1, 1), hoy)
    edad = calcular_edad(fecha_nac, hoy)
    paciente = {
        "id_paciente": id_paciente,
        "nombre": nombre,
        "fecha_nacimiento": fecha_nac.isoformat(),
        "edad": edad,
        "genero": genero,
        "consultas": [hacer_consulta(fecha_nac, hoy) for _ in range(random.randint(1, 3))],
    }
    if random.random() < 0.35:
        paciente["cirugias"] = [
            hacer_cirugia(id_paciente * 10 + i + 1, fecha_nac)
            for i in range(random.randint(1, 2))
        ]
    return paciente

def hacer_tutor(id_tutor, hoy=None):
    nombre_tutor = (
        f"{random.choice(NOMBRES_MASCULINOS + NOMBRES_FEMENINOS)} "
        f"{random.choice(APELLIDOS)} {random.choice(APELLIDOS)}"
    )
    return {
        "id_tutor": id_tutor,
        "tutor": nombre_tutor,
        "pacientes": [hacer_paciente(id_tutor * 10 + i + 1, hoy) for i in range(random.randint(1, 3))],
    }

def main():
    hoy = datetime.date(2026, 10, 29)
    datos = [hacer_tutor(i, hoy) for i in range(1, 101)]

    with open("ejemplo.schema.json", "r", encoding="utf-8") as f:
        schema = json.load(f)

    # format: "date" se activa con el FormatChecker
    validador = Draft202012Validator(schema, format_checker=FormatChecker())
    errores = []
    for i, doc in enumerate(datos, start=1):
        for err in validador.iter_errors(doc):
            errores.append(f"Tutor #{i} (id_tutor={doc['id_tutor']}): {list(err.absolute_path)} -> {err.message}")

    with open("base_proyecto.json", "w", encoding="utf-8") as f:
        json.dump(datos, f, ensure_ascii=False, indent=2)

    n_pacientes = sum(len(t["pacientes"]) for t in datos)
    n_consultas = sum(len(p["consultas"]) for t in datos for p in t["pacientes"])
    n_cirugias = sum(len(p.get("cirugias", [])) for t in datos for p in t["pacientes"])
    print(f"Archivo generado: base_proyecto.json")
    print(f"Tutores: {len(datos)} | Pacientes: {n_pacientes} | Consultas: {n_consultas} | Cirugías: {n_cirugias}")
    if errores:
        print(f"VALIDACIÓN FALLIDA ({len(errores)} errores):")
        for e in errores[:20]:
            print(" -", e)
    else:
        print("VALIDACIÓN: los 100 documentos cumplen el esquema ✔")

if __name__ == "__main__":
    main()
