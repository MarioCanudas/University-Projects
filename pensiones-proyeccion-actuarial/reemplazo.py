"""
Funciones auxiliares para la matriz de reemplazo y proyección de pensionados.

Este módulo complementa el notebook principal con la lógica necesaria para:
- Separar las probabilidades de supervivencia entre activos y pensionados.
- Construir la matriz de permanencia de empleados activos.
- Determinar bajas esperadas por categoría laboral.
- Construir cohortes de reemplazo con los empleados modelo (con reemplazo
  cascada de las propias cohortes).
- Proyectar la transición de activos a pensionados.
"""

import numpy as np
import pandas as pd


# ──────────────────────────────────────────────────────────────────────────────
# 1. Matrices de supervivencia pura (solo mortalidad) para pensionados
# ──────────────────────────────────────────────────────────────────────────────

def construir_matrices_mortalidad(demograficos: pd.DataFrame):
    """Construye matrices de supervivencia usando SOLO mortalidad (Hqx/Mqx).

    Estas matrices se usan para la fase de pensionado, donde ya no aplican
    renuncia ni invalidez.

    Devuelve HP_mort y MP_mort con la misma estructura que HP y MP del notebook.
    """
    Hqx = demograficos["Hqx"].values
    Mqx = demograficos["Mqx"].values
    n = len(Hqx)

    HP_mort = np.identity(n)
    MP_mort = np.identity(n)

    for j in range(n):
        for i in range(j + 1, n):
            HP_mort[i, j] = HP_mort[i - 1, j] * (1.0 - Hqx[i - 1])
            MP_mort[i, j] = MP_mort[i - 1, j] * (1.0 - Mqx[i - 1])

    return HP_mort, MP_mort


# ──────────────────────────────────────────────────────────────────────────────
# 2. Permanencia de empleados activos originales
# ──────────────────────────────────────────────────────────────────────────────

def años_hasta_retiro(edad_actual: int, edad_retiro: int):
    """Años completos que faltan para alcanzar la edad de retiro."""
    return max(0, edad_retiro - edad_actual)


def construir_permanencia_activos(nomina, matriz_tpx, hipotesis):
    """Construye la matriz de permanencia de empleados activos (anual).

    Para cada empleado activo (columna j en matriz_tpx), determina en qué año
    deja de ser activo por jubilación, y aplica la supervivencia acumulada
    hasta ese punto.

    Devuelve:
        permanencia: array (100, N_activos) con la fracción esperada de cada
                     empleado que permanece activo en cada año.
        año_retiro:  array (N_activos,) con el año de proyección en que se
                     jubila cada empleado (0-indexed).
    """
    años = hipotesis["años_proyeccion"]
    edad_retiro = hipotesis["edad_retiro"]
    N = len(nomina)

    permanencia = np.zeros((años, N), dtype=np.float64)
    año_retiro_arr = np.zeros(N, dtype=np.int32)

    for j, empleado in nomina.iterrows():
        edad = hipotesis["edad_act"](empleado["Fecha de Nacimiento"])
        ar = años_hasta_retiro(edad, edad_retiro)
        año_retiro_arr[j] = ar

        # La tpx ya incluye todos los decrementos (mortalidad+renuncia+invalidez)
        # para edades < 65 y solo mortalidad para >= 65.
        # Solo mantenemos la parte activa (antes de jubilación).
        for t in range(min(ar, años)):
            permanencia[t, j] = matriz_tpx[t, j]

    return permanencia, año_retiro_arr


# ──────────────────────────────────────────────────────────────────────────────
# 3. Bajas esperadas de activos originales por categoría
# ──────────────────────────────────────────────────────────────────────────────

# Mapeo de categoría del notebook (normaliza Directivo -> Director)
CAT_MAP = {"Analista": "Analista", "Gerente": "Gerente",
           "Director": "Director", "Directivo": "Director"}
CATEGORIAS = ["Analista", "Gerente", "Director"]


def calcular_bajas_por_categoria(nomina, permanencia, año_retiro_arr, hipotesis):
    """Calcula las bajas esperadas por categoría laboral en cada año.

    Distingue entre:
    - Bajas por salida durante el año (mortalidad + renuncia + invalidez):
      diferencia en permanencia de un año a otro.
    - Bajas por jubilación: la permanencia remanente en el año de retiro.

    Devuelve:
        bajas_cat: dict con claves = categoría, valores = array (100,) con
                   el número esperado de bajas totales por año.
        bajas_jub_cat: dict con bajas por jubilación por categoría.
        bajas_otras_cat: dict con bajas por otras causas (muerte/renuncia/inv).
    """
    años = hipotesis["años_proyeccion"]

    bajas_cat = {c: np.zeros(años) for c in CATEGORIAS}
    bajas_jub_cat = {c: np.zeros(años) for c in CATEGORIAS}
    bajas_otras_cat = {c: np.zeros(años) for c in CATEGORIAS}

    for j, empleado in nomina.iterrows():
        cat = CAT_MAP.get(empleado["Categoría"], empleado["Categoría"])
        ar = año_retiro_arr[j]

        for t in range(min(ar, años)):
            prev = 1.0 if t == 0 else permanencia[t - 1, j]
            curr = permanencia[t, j]
            baja = prev - curr
            if baja > 0:
                bajas_otras_cat[cat][t] += baja

        # Jubilación: lo que queda al final del último año activo
        if ar < años:
            remanente = permanencia[ar - 1, j] if ar > 0 else 1.0
            bajas_jub_cat[cat][ar] += remanente

    for c in CATEGORIAS:
        bajas_cat[c] = bajas_jub_cat[c] + bajas_otras_cat[c]

    return bajas_cat, bajas_jub_cat, bajas_otras_cat


# ──────────────────────────────────────────────────────────────────────────────
# 4. Vectores de tpx para empleados modelo
# ──────────────────────────────────────────────────────────────────────────────

def _construir_tpx_activa_modelo(edad_ingreso, genero, demograficos, hipotesis):
    """Supervivencia acumulada del modelo en fase activa (todos los decrementos).

    Devuelve array de longitud (edad_retiro - edad_ingreso) con tpx[0] = 1.0.
    """
    qx = demograficos["Hqtaux" if genero == "Masculino" else "Mqtaux"].values
    edad_retiro = hipotesis["edad_retiro"]
    n = edad_retiro - edad_ingreso

    tpx = np.ones(n, dtype=np.float64)
    for t in range(1, n):
        edad_t = edad_ingreso + t - 1
        if edad_t < len(qx):
            tpx[t] = tpx[t - 1] * (1.0 - qx[edad_t])
        else:
            tpx[t] = 0.0
    return tpx


def _construir_tpx_pension_modelo(genero, demograficos, hipotesis):
    """Supervivencia acumulada por mortalidad pura desde edad_retiro.

    Devuelve array de longitud (edad_max - edad_retiro + 1) con tpx[0] = 1.0.
    """
    qx = demograficos["Hqx" if genero == "Masculino" else "Mqx"].values
    edad_retiro = hipotesis["edad_retiro"]
    edad_max = hipotesis["edad_max"]
    n = edad_max - edad_retiro + 1

    tpx = np.ones(n, dtype=np.float64)
    for t in range(1, n):
        edad_t = edad_retiro + t - 1
        if edad_t < len(qx):
            tpx[t] = tpx[t - 1] * (1.0 - qx[edad_t])
        else:
            tpx[t] = 0.0
    return tpx


# ──────────────────────────────────────────────────────────────────────────────
# 5. Salarios y beneficios modelo
# ──────────────────────────────────────────────────────────────────────────────

def construir_salarios_modelo(empleado_modelo, hipotesis, año_ingreso):
    """Genera el vector de salarios mensuales de un empleado modelo.

    Los salarios se generan desde el mes de ingreso de la cohorte hasta el
    mes de jubilación del empleado modelo.

    Devuelve:
        inicio_mes: Índice del primer mes con salario (en la proyección global).
        salarios: Array de salarios mensuales hasta jubilación.
    """
    salario = empleado_modelo["Salario Base Mensual"]
    edad_ingreso = empleado_modelo["Edad"]
    edad_retiro = hipotesis["edad_retiro"]
    inc_salarial = hipotesis["inc_salarial"]
    meses_proyeccion = hipotesis["años_proyeccion"] * 12

    inicio_mes = año_ingreso * 12
    años_hasta_jub = edad_retiro - edad_ingreso
    meses_activo = años_hasta_jub * 12

    meses_max = meses_proyeccion - inicio_mes
    meses_salario = min(meses_activo, meses_max)

    if meses_salario <= 0:
        return inicio_mes, np.array([], dtype=np.float64)

    años_transcurridos = np.arange(meses_salario) // 12
    salarios = salario * (1 + inc_salarial) ** años_transcurridos

    return inicio_mes, salarios.astype(np.float64)


def construir_beneficios_modelo(salarios_tuple, empleado_modelo, hipotesis, año_ingreso):
    """Genera el vector de beneficios mensuales de un empleado modelo.

    Requiere >= 15 años de servicio. Calcula promedio de últimos 60 meses
    salariales. Incrementa con inc_pension.

    Devuelve:
        inicio_mes_ben: Índice del primer mes de beneficio.
        beneficios: Array de beneficios mensuales.
    """
    inicio_mes_sal, salarios = salarios_tuple
    edad_ingreso = empleado_modelo["Edad"]
    edad_retiro = hipotesis["edad_retiro"]
    inc_pension = hipotesis["inc_pension"]
    meses_proyeccion = hipotesis["años_proyeccion"] * 12

    años_servicio = edad_retiro - edad_ingreso
    if años_servicio < 15:
        return meses_proyeccion, np.array([], dtype=np.float64)

    meses_activo = años_servicio * 12
    inicio_mes_ben = inicio_mes_sal + meses_activo

    if inicio_mes_ben >= meses_proyeccion:
        return inicio_mes_ben, np.array([], dtype=np.float64)

    if len(salarios) < 60:
        promedio_60 = salarios.mean() if len(salarios) > 0 else 0.0
    else:
        promedio_60 = salarios[-60:].mean()

    meses_pension = meses_proyeccion - inicio_mes_ben
    años_transcurridos = np.arange(meses_pension) // 12
    beneficios = promedio_60 * (1 + inc_pension) ** años_transcurridos

    return inicio_mes_ben, beneficios.astype(np.float64)


# ──────────────────────────────────────────────────────────────────────────────
# 6. Construcción completa con reemplazo cascada
# ──────────────────────────────────────────────────────────────────────────────

def construir_proyeccion_reemplazo(
    nomina, pensiones, empleados_modelo, demograficos,
    matriz_salarios, matriz_beneficios, matriz_tpx,
    hipotesis
):
    """Construye la proyección completa de reemplazo con cascada.

    El reemplazo es cascada: las cohortes de reemplazo también pierden
    empleados (mortalidad, renuncia, invalidez, jubilación), y esas bajas
    se reemplazan con nuevas cohortes del mismo tipo.

    Proceso año por año:
    1. Se determina la tpx base de cada empleado modelo (precalculada).
    2. Se calculan las bajas de activos originales.
    3. Para cada año t, se acumulan:
       - Bajas de originales en t.
       - Bajas de cohortes anteriores en t (por decrementos + jubilación).
       - Esas bajas generan la cohorte de reemplazo del año t.
    4. Los resultados se integran en matrices finales.

    Devuelve un diccionario con todas las matrices y resultados.
    """
    años = hipotesis["años_proyeccion"]
    meses = años * 12
    edad_retiro = hipotesis["edad_retiro"]
    N_activos = len(nomina)
    N_pensionados = len(pensiones)

    # ── Paso 1: Permanencia y bajas de originales ──
    permanencia, año_retiro_arr = construir_permanencia_activos(
        nomina, matriz_tpx, hipotesis
    )
    bajas_orig, bajas_jub_orig, bajas_otras_orig = calcular_bajas_por_categoria(
        nomina, permanencia, año_retiro_arr, hipotesis
    )

    # ── Paso 2: Pre-calcular tpx y trayectorias de cada modelo ──
    cat_modelo_map = {
        "Analista": empleados_modelo[
            empleados_modelo["Categoría"] == "Analista"
        ].iloc[0],
        "Gerente": empleados_modelo[
            empleados_modelo["Categoría"] == "Gerente"
        ].iloc[0],
        "Director": empleados_modelo[
            empleados_modelo["Categoría"].isin(["Director", "Directivo"])
        ].iloc[0],
    }

    modelo_info = {}
    for cat in CATEGORIAS:
        mod = cat_modelo_map[cat]
        edad_mod = mod["Edad"]
        genero_mod = mod["Género"]
        años_hasta_jub = edad_retiro - edad_mod
        tiene_pension = años_hasta_jub >= 15

        tpx_act = _construir_tpx_activa_modelo(
            edad_mod, genero_mod, demograficos, hipotesis
        )
        tpx_pen = _construir_tpx_pension_modelo(
            genero_mod, demograficos, hipotesis
        )
        sobrevive_jub = tpx_act[-1] if len(tpx_act) > 0 else 1.0

        modelo_info[cat] = {
            "edad": edad_mod,
            "genero": genero_mod,
            "años_hasta_jub": años_hasta_jub,
            "tiene_pension": tiene_pension,
            "tpx_activa": tpx_act,
            "tpx_pension": tpx_pen,
            "sobrevive_jub": sobrevive_jub,
            "salario": mod["Salario Base Mensual"],
        }

    # ── Paso 3: Reemplazo cascada año por año ──
    # n_cohorte[t][cat] = número de personas contratadas en año t de cat
    n_cohorte = [{c: 0.0 for c in CATEGORIAS} for _ in range(años)]

    # Activos de cohortes en cada año: activos_coh[t][cat] = headcount activo
    # Precalcular la contribución de cada cohorte al headcount por año
    # Una cohorte contratada en año s con n personas tiene n * tpx_act[t-s]
    # activos en año t (para t < s + años_hasta_jub)

    # Bajas totales por categoría y año
    bajas_total = {c: np.zeros(años) for c in CATEGORIAS}
    bajas_jub_total = {c: np.zeros(años) for c in CATEGORIAS}
    bajas_otras_total = {c: np.zeros(años) for c in CATEGORIAS}

    for t in range(años):
        for cat in CATEGORIAS:
            info = modelo_info[cat]
            tpx = info["tpx_activa"]
            aj = info["años_hasta_jub"]

            # Bajas de originales
            bajas_t = bajas_orig[cat][t]
            bajas_jub_t = bajas_jub_orig[cat][t]
            bajas_otras_t = bajas_otras_orig[cat][t]

            # Bajas de cohortes anteriores en año t
            for s in range(t):
                n_s = n_cohorte[s][cat]
                if n_s < 1e-12:
                    continue
                t_rel = t - s  # Años desde contratación

                # ¿Se jubila esta cohorte en este año?
                if t_rel == aj:
                    # Jubilación: lo que sobrevive al final del año previo
                    if t_rel > 0 and t_rel - 1 < len(tpx):
                        jub = n_s * tpx[t_rel - 1]
                    else:
                        jub = n_s
                    bajas_jub_t += jub
                    bajas_t += jub
                elif t_rel < aj and t_rel < len(tpx):
                    # Bajas por decrementos (mortalidad+renuncia+invalidez)
                    if t_rel == 0:
                        prev = n_s * 1.0
                    else:
                        prev = n_s * tpx[t_rel - 1]
                    curr = n_s * tpx[t_rel]
                    baja = prev - curr
                    if baja > 0:
                        bajas_otras_t += baja
                        bajas_t += baja

            # También bajas de la cohorte contratada EN este año t
            # (decrementos durante el primer año):
            # La cohorte del año t se contrata al inicio de t, así que para t
            # la tpx[0] = 1.0 y no hay baja aún (la baja ocurre entre t y t+1).
            # Esto se resolverá cuando se procese t+1.

            bajas_total[cat][t] = bajas_t
            bajas_jub_total[cat][t] = bajas_jub_t
            bajas_otras_total[cat][t] = bajas_otras_t

            # La cohorte de reemplazo del año t tiene n = bajas_t personas
            n_cohorte[t][cat] = bajas_t

    # ── Paso 4: Construir diccionario de cohortes ──
    cohortes = {}
    for t in range(años):
        for cat in CATEGORIAS:
            n = n_cohorte[t][cat]
            if n < 1e-12:
                continue

            info = modelo_info[cat]
            inicio_sal, salarios = construir_salarios_modelo(
                cat_modelo_map[cat], hipotesis, t
            )
            inicio_ben, beneficios = construir_beneficios_modelo(
                (inicio_sal, salarios), cat_modelo_map[cat], hipotesis, t
            )

            año_jub = t + info["años_hasta_jub"]
            tpx_act_recortada = info["tpx_activa"][:min(
                info["años_hasta_jub"], años - t
            )].copy()
            tpx_pen_recortada = info["tpx_pension"][:max(
                0, años - año_jub
            )].copy() if año_jub < años else np.array([])

            cohortes[(t, cat)] = {
                "n_reemplazos": n,
                "inicio_sal": inicio_sal,
                "salarios": salarios,
                "inicio_ben": inicio_ben,
                "beneficios": beneficios,
                "tpx_activa": tpx_act_recortada,
                "tpx_pension": tpx_pen_recortada,
                "sobrevive_jub": info["sobrevive_jub"],
                "tiene_pension": info["tiene_pension"],
                "año_jubilacion": año_jub,
            }

    # ── Paso 5: Matrices de activos ──
    activos_orig = permanencia.sum(axis=1)
    activos_reemplazo = {c: np.zeros(años) for c in CATEGORIAS}

    for (año, cat), coh in cohortes.items():
        n = coh["n_reemplazos"]
        tpx = coh["tpx_activa"]
        for t_rel in range(len(tpx)):
            año_t = año + t_rel
            if año_t < años:
                activos_reemplazo[cat][año_t] += n * tpx[t_rel]

    activos_total = activos_orig.copy()
    for c in CATEGORIAS:
        activos_total += activos_reemplazo[c]

    # ── Paso 6: Matrices de pensionados ──
    pensionados_existentes = np.zeros(años)
    for j in range(N_pensionados):
        col = N_activos + j
        for t in range(años):
            pensionados_existentes[t] += matriz_tpx[t, col]

    pensionados_orig = np.zeros(años)
    for j in range(N_activos):
        ar = año_retiro_arr[j]
        if ar >= años:
            continue
        sobrevive = permanencia[ar - 1, j] if ar > 0 else 1.0
        for t in range(ar, años):
            if ar > 0 and matriz_tpx[ar - 1, j] > 0:
                ratio = matriz_tpx[t, j] / matriz_tpx[ar - 1, j]
            elif ar == 0:
                ratio = matriz_tpx[t, j]
            else:
                ratio = 0.0
            pensionados_orig[t] += sobrevive * ratio

    pensionados_reemplazo = {c: np.zeros(años) for c in CATEGORIAS}
    for (año, cat), coh in cohortes.items():
        n = coh["n_reemplazos"]
        año_jub = coh["año_jubilacion"]
        if not coh["tiene_pension"] or año_jub >= años:
            continue
        sobrevive_jub = coh["sobrevive_jub"]
        tpx_pen = coh["tpx_pension"]
        for t in range(año_jub, años):
            t_rel = t - año_jub
            if t_rel < len(tpx_pen):
                pensionados_reemplazo[cat][t] += n * sobrevive_jub * tpx_pen[t_rel]

    pensionados_total = pensionados_existentes + pensionados_orig
    for c in CATEGORIAS:
        pensionados_total += pensionados_reemplazo[c]

    # ── Paso 7: Matrices económicas ──
    salarios_activos_orig = np.zeros(meses)
    for j in range(N_activos):
        for m in range(meses):
            año_m = m // 12
            if año_m < años:
                salarios_activos_orig[m] += (
                    matriz_salarios[m, j] * permanencia[año_m, j]
                )

    beneficios_pensionados_orig = np.zeros(meses)
    for j in range(N_pensionados):
        col = N_activos + j
        for m in range(meses):
            año_m = m // 12
            if año_m < años:
                beneficios_pensionados_orig[m] += (
                    matriz_beneficios[m, col] * matriz_tpx[año_m, col]
                )

    beneficios_activos_jub = np.zeros(meses)
    for j in range(N_activos):
        for m in range(meses):
            año_m = m // 12
            if año_m < años and matriz_beneficios[m, j] > 0:
                beneficios_activos_jub[m] += (
                    matriz_beneficios[m, j] * matriz_tpx[año_m, j]
                )

    salarios_reemplazo = {c: np.zeros(meses) for c in CATEGORIAS}
    beneficios_reemplazo_jub = {c: np.zeros(meses) for c in CATEGORIAS}

    for (año, cat), coh in cohortes.items():
        n = coh["n_reemplazos"]
        tpx_act = coh["tpx_activa"]
        inicio_sal = coh["inicio_sal"]
        salarios = coh["salarios"]
        inicio_ben = coh["inicio_ben"]
        beneficios = coh["beneficios"]
        tpx_pen = coh["tpx_pension"]
        sobrevive_jub = coh["sobrevive_jub"]
        año_jub = coh["año_jubilacion"]

        # Salarios ponderados por supervivencia activa
        for m in range(len(salarios)):
            mes_global = inicio_sal + m
            if mes_global >= meses:
                break
            año_rel = (mes_global // 12) - año
            if 0 <= año_rel < len(tpx_act):
                salarios_reemplazo[cat][mes_global] += (
                    n * salarios[m] * tpx_act[año_rel]
                )

        # Beneficios ponderados por supervivencia pensionada
        if coh["tiene_pension"] and len(beneficios) > 0:
            for m in range(len(beneficios)):
                mes_global = inicio_ben + m
                if mes_global >= meses:
                    break
                año_rel_pen = (mes_global // 12) - año_jub
                if 0 <= año_rel_pen < len(tpx_pen):
                    beneficios_reemplazo_jub[cat][mes_global] += (
                        n * beneficios[m] * sobrevive_jub * tpx_pen[año_rel_pen]
                    )

    # ── Paso 8: DataFrame resumen de reemplazo ──
    registros = []
    for t in range(años):
        fila = {"año": t + 1}
        for cat in CATEGORIAS:
            fila[f"bajas_jub_{cat}"] = bajas_jub_total[cat][t]
            fila[f"bajas_otras_{cat}"] = bajas_otras_total[cat][t]
            fila[f"bajas_total_{cat}"] = bajas_total[cat][t]
            fila[f"contrataciones_{cat}"] = n_cohorte[t][cat]
        fila["bajas_total"] = sum(bajas_total[c][t] for c in CATEGORIAS)
        fila["contrataciones_total"] = sum(n_cohorte[t][c] for c in CATEGORIAS)
        registros.append(fila)
    df_reemplazo = pd.DataFrame(registros)

    return {
        # Permanencia de originales
        "permanencia": permanencia,
        "año_retiro_arr": año_retiro_arr,
        # Bajas de originales
        "bajas_orig": bajas_orig,
        "bajas_jub_orig": bajas_jub_orig,
        "bajas_otras_orig": bajas_otras_orig,
        # Bajas totales (originales + cohortes)
        "bajas_total": bajas_total,
        "bajas_jub_total": bajas_jub_total,
        "bajas_otras_total": bajas_otras_total,
        # Cohortes
        "cohortes": cohortes,
        "n_cohorte": n_cohorte,
        "modelo_info": modelo_info,
        # Activos
        "activos_orig": activos_orig,
        "activos_reemplazo": activos_reemplazo,
        "activos_total": activos_total,
        # Pensionados
        "pensionados_existentes": pensionados_existentes,
        "pensionados_orig": pensionados_orig,
        "pensionados_reemplazo": pensionados_reemplazo,
        "pensionados_total": pensionados_total,
        # Económicas
        "salarios_activos_orig": salarios_activos_orig,
        "salarios_reemplazo": salarios_reemplazo,
        "beneficios_pensionados_orig": beneficios_pensionados_orig,
        "beneficios_activos_jub": beneficios_activos_jub,
        "beneficios_reemplazo_jub": beneficios_reemplazo_jub,
        # Resumen
        "df_reemplazo": df_reemplazo,
    }
