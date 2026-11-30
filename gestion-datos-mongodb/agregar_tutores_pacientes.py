"""Agrega 50 expedientes a base_proyecto.json donde el paciente es el propio tutor (mayor de edad) y revalida todo."""
import json
import random
import datetime
from jsonschema import Draft202012Validator, FormatChecker

random.seed(7)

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
    "Salbutamol inhalador", "Antiinflamatorio tópico", "Antibiótico oral de amplio espectro",
]
TIPOS_CIRUGIA = [
    "Apendicectomía", "Hernioplastia inguinal", "Cirugía de cataratas",
    "Colecistectomía laparoscópica", "Cirugía de rodilla (artroscopia)",
    "Extracción de muelas del juicio", "Resección de quiste", "Cirugía de columna",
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
    "El paciente acude por cuenta propia (adulto responsable de su propio expediente).",
    "No se observaron efectos adversos al medicamento.",
]
FORMAS_PAGO = ["efectivo", "tarjeta", "transferencia"]
HOY = datetime.date(2026, 10, 29)

def fecha_aleatoria(inicio, fin):
    return inicio + datetime.timedelta(days=random.randint(0, (fin - inicio).days))

def fecha_aleatoria_2020_2026():
    return datetime.date(random.randint(2020, 2026), random.randint(1, 12),
                         random.randint(1, [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][random.randint(1, 12) - 1]))

def calcular_edad(fecha_nac, hoy=HOY):
    return hoy.year - fecha_nac.year - ((hoy.month, hoy.day) < (fecha_nac.month, fecha_nac.day))

def hacer_pago():
    pago = {
        "cantidad": round(random.uniform(150, 9500), 2),
        "forma_pago": random.choice(FORMAS_PAGO),
    }
    if random.random() < 0.6:
        pago["factura"] = random.random() < 0.5
    r = random.random()
    if r < 0.4:
        pago["descuento"] = random.choice([0, 5, 10, 15, 20])
    elif r < 0.7:
        pago["descuento"] = None
    return pago

def hacer_consulta(fecha_nac):
    fecha_consulta = fecha_aleatoria(max(fecha_nac, datetime.date(2024, 1, 1)), HOY)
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
    con_anestesia = random.choice([True, True, True, False])
    cirugia = {
        "id_cirugia": id_cirugia,
        "fecha": fecha_aleatoria(max(fecha_nac, datetime.date(2024, 1, 1)), HOY).isoformat(),
        "tipo": random.choice(TIPOS_CIRUGIA),
        "anestesia": con_anestesia,
    }
    cirugia["anestesiologo"] = random.choice(ANESTESIOLOGOS) if con_anestesia and random.random() < 0.5 else None
    if random.random() < 0.4:
        cirugia["notas"] = random.choice(NOTAS)
    cirugia["pago"] = hacer_pago()
    return cirugia

def hacer_expediente_extranio(id_tutor):
    """Tutor adulto que es su propio paciente: consultas y cirugías, sin dependientes."""
    genero = random.choice(["M", "F"])
    nombre = (f"{random.choice(NOMBRES_MASCULINOS if genero == 'M' else NOMBRES_FEMENINOS)} "
              f"{random.choice(APELLIDOS)} {random.choice(APELLIDOS)}")
    # Mayor de edad (18-80 años): nacimiento entre HOY-80a y HOY-18a
    fecha_nac = fecha_aleatoria(datetime.date(1946, 1, 1), datetime.date(2008, 10, 29))
    edad = calcular_edad(fecha_nac)
    while edad < 18:  # por seguridad, si cayó menor de edad se recalcula
        fecha_nac = fecha_aleatoria(datetime.date(1946, 1, 1), datetime.date(2008, 10, 29))
        edad = calcular_edad(fecha_nac)
    paciente = {
        "id_paciente": id_tutor * 10 + 1,
        "nombre": nombre,
        "fecha_nacimiento": fecha_nac.isoformat(),
        "edad": edad,
        "genero": genero,
        "consultas": [hacer_consulta(fecha_nac) for _ in range(random.randint(1, 3))],
    }
    if random.random() < 0.3:
        paciente["cirugias"] = [hacer_cirugia(id_tutor * 10 + 2, fecha_nac)]
    return {"id_tutor": id_tutor, "tutor": nombre, "pacientes": [paciente]}

def main():
    with open("base_proyecto.json", "r", encoding="utf-8") as f:
        datos = json.load(f)

    existen = {d["id_tutor"] for d in datos}
    agregados = []
    id_tutor = 101
    while len(agregados) < 50:
        exp = hacer_expediente_extranio(id_tutor)
        if id_tutor not in existen:
            agregados.append(exp)
        id_tutor += 1

    datos.extend(agregados)

    with open("base_proyecto.json", "w", encoding="utf-8") as f:
        json.dump(datos, f, ensure_ascii=False, indent=2)

    # Validación de TODO el archivo
    schema = json.load(open("ejemplo.schema.json", encoding="utf-8"))
    validador = Draft202012Validator(schema, format_checker=FormatChecker())
    errores = [f"Doc #{i}: {list(e.absolute_path)} -> {e.message}"
               for i, d in enumerate(datos, 1) for e in validador.iter_errors(d)]

    # Regla de negocio: en los nuevos, el paciente debe ser el mismo tutor y mayor de edad
    problemas_negocio = []
    for d in datos[100:]:
        if len(d["pacientes"]) != 1 or d["pacientes"][0]["nombre"] != d["tutor"]:
            problemas_negocio.append(f"id_tutor={d['id_tutor']}: el paciente no es el mismo tutor")
        if d["pacientes"][0]["edad"] < 18:
            problemas_negocio.append(f"id_tutor={d['id_tutor']}: edad {d['pacientes'][0]['edad']} < 18")

    n_ad = sum(1 for d in datos[100:] if d["pacientes"][0]["edad"] >= 18)
    print(f"Expedientes añadidos: {len(agregados)} (ids {datos[100]['id_tutor']}–{datos[-1]['id_tutor']})")
    print(f"De esos 50: {n_ad} con edad >= 18 | rango de edades: "
          f"{min(p['edad'] for d in datos[100:] for p in d['pacientes'])}–"
          f"{max(p['edad'] for d in datos[100:] for p in d['pacientes'])} años")
    print(f"Validación de esquema ({len(datos)} documentos): "
          f"{'0 errores ✔' if not errores else f'{len(errores)} ERRORES: ' + str(errores[:10])}")
    print(f"Regla 'paciente = tutor y mayor de edad': {'0 problemas ✔' if not problemas_negocio else problemas_negocio}")

if __name__ == "__main__":
    main()
