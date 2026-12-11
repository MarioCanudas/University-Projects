// ============================================================================
// REPORTE ACTUARIAL — OPERADORA LOGÍSTICA DEL SURESTE (OLS)
// Fecha de valuación: 31 de diciembre de 2026
// ============================================================================

#import "template.typ": *

#let nombre_consultora = "Consultoría EME"
#let nombre_cliente = "Operadora Logística del Sureste (OLS)"
#let fecha_valuacion = "31 de diciembre de 2026"
#let fecha_entrega = "6 de diciembre de 2026"

#show: configurar_reporte.with(
  firma: nombre_consultora,
  cliente: nombre_cliente,
  fecha_valuacion: "31/12/2026",
  fecha_entrega: "06/12/2026",
)

// ============================================================================
// 0. PORTADA E ÍNDICES
// ============================================================================
#portada(
  cliente: nombre_cliente,
  titulo: "Reporte de valuación actuarial",
  subtitulo: "Diagnóstico de suficiencia y alternativas de financiamiento para pensiones complementarias y primas de antigüedad (Grupo abierto 2026–2126)",
  consultora: nombre_consultora,
  institucion: "Consultoría EME · Equipo Actuarial — Facultad de Matemáticas, Universidad Autónoma de Yucatán (UADY)",
  fecha_valuacion: fecha_valuacion,
  fecha_entrega: fecha_entrega,
  logo: "imagenes/00_portada/logo_eme.png",
)

#indice(titulo: "Contenido", profundidad: 3)
#indice_tablas()
#indice_figuras()

// ============================================================================
// 1. RESUMEN EJECUTIVO
// ============================================================================
= Resumen ejecutivo

El presente informe documenta los resultados de la valuación actuarial de los compromisos laborales a largo plazo de *Operadora Logística del Sureste (OLS)* derivados de su esquema complementario de pensiones por jubilación y de sus primas quinquenales de antigüedad, con fecha focal al *31 de diciembre de 2026*. El análisis se realiza en pesos mexicanos (*MXN*) sobre un horizonte de proyección de *100 años (2026–2126)* bajo un esquema de *grupo abierto* (es decir, considerando tanto a la plantilla vigente como a las futuras contrataciones que reemplazan cada baja) @ols2026.

El estudio se solicita en el marco de una *auditoría financiera previa a una potencial fusión corporativa*, con el propósito de brindar a la Dirección General y al equipo auditor respuestas claras sobre dos preguntas centrales: *(1)* si el régimen actual de contribuciones (`8.00%` aportado por la empresa y `12.00%` aportado por el trabajador, para un total de `20.00%` de la nómina) es autosuficiente a largo plazo, y *(2)* qué esquemas alternativos garantizan el equilibrio financiero al cierre del horizonte de proyección.

#indicadores(
  indicador("Reserva inicial", "$10.50M", detalle: "Fondo constituido al 31/12/2026"),
  indicador("GAP requerido", "27.07%", detalle: "+7.07 puntos porcentuales vs. 20% actual"),
  indicador("Déficit actuarial", "-$454.68M", detalle: "Cobertura actual del 74.05% del pasivo", destacado: true),
)

#indicadores(
  indicador("Agotamiento vigente (20%)", "2075", detalle: "48 años completos de suficiencia", destacado: true),
  indicador("GAP Escalonado (Inicio)", "19.68%", detalle: "Sube 15% por etapa hasta 29.93%"),
  indicador("Cierre 2126 (Propuestas)", "$0.00", detalle: "Equilibrio actuarial al final del horizonte"),
)

*Veredicto ejecutivo de diagnóstico.* Bajo las reglas contractuales vigentes y las hipótesis financieras proporcionadas por OLS —una *tasa de interés técnico* (rendimiento anual esperado del fondo utilizado para descontar flujos futuros) de `4.00%`, una *tasa anual de crecimiento salarial* de `3.50%` y un *incremento anual a pensiones* de `2.50%`—, el plan presenta un *déficit actuarial de #box[-\$454.68M] MXN*#ref_nota(6). Los activos totales proyectados cubren únicamente el `74.05%` del valor presente de las obligaciones futuras. Aunque la reserva acumula un máximo de `$506.20M` en `2059`, a partir de `2048` los pagos anuales superan a las aportaciones y el fondo se agota por completo en el año *2075* (dejando *48 años completos de suficiencia* y acumulando un pasivo no fondeado cercano a #box[`-$22,963.67M`] hacia `2126`)#ref_nota(7).

*Alternativas sostenibles evaluadas.* Para eliminar el déficit y cerrar exactamente en `$0.00` al término de los 100 años, se modelaron dos propuestas financieras sostenibles#ref_nota(8):

- *Propuesta 1 — Prima Media General (`GAP`, tasa nivelada constante de `27.07%`):* eleva la aportación total conjunta en `+7.07` *puntos porcentuales* (`pp`, diferencia aritmética directa entre porcentajes) respecto al `20.00%` actual. Se presentan tres alternativas de reparto entre empresa y trabajador (`Variante 1A`: empresa fija `8.00%` y trabajador `19.07%`; `Variante 1B`: reparto equitativo `50% / 50%` de `13.53%` cada uno; `Variante 1C`: `1/3` empresa `9.02%` y `2/3` trabajador `18.04%`). Las tres variantes acumulan una reserva máxima de `$2,183.80M` en `2099`.
- *Propuesta 2 — GAP Escalonado en cuatro periodos de control (`+15%` por etapa):* OLS mantiene una aportación patronal de 8.00 % del salario durante toda la proyección. La aportación del trabajador es de 11.68 % entre 2027 y 2035, 14.63 % entre 2036 y 2045, 18.02 % entre 2046 y 2065 y 21.93 % entre 2066 y 2126. Las tasas conjuntas correspondientes son 19.68 %, 22.63 %, 26.02 % y 29.93 %. Durante los primeros nueve años de aportación, la cuota laboral queda 0.32 puntos porcentuales por debajo del 12.00 % vigente. A partir de 2036 supera ese porcentaje.

#tabla(
  encabezados: (
    "Esquema / Propuesta",
    "Tasa Emp.",
    "Tasa Trab.",
    "Tasa Total",
    "Reserva Máx.",
    "Reserva 2075",
    "Reserva 2126",
    "Diagnóstico",
  ),
  filas: (
    ("Condiciones actuales (Vigente)", "8.00%", "12.00%", "20.00%", "$506.20M", "-$10.57M", "-$22,963.67M", "Déficit (agota 2075)"),
    ("Propuesta 1A — GAP (Emp. 8% fija)", "8.00%", "19.07%", "27.07%", "$2,183.80M", "$1,700.07M", "$0.00", "Suficiente"),
    ("Propuesta 1B — GAP (Reparto 50/50)", "13.53%", "13.53%", "27.07%", "$2,183.80M", "$1,700.07M", "$0.00", "Suficiente"),
    ("Propuesta 1C — GAP (1/3 Emp. / 2/3 Trab.)", "9.02%", "18.04%", "27.07%", "$2,183.80M", "$1,700.07M", "$0.00", "Suficiente"),
    ("Propuesta 2 — GAP Escalonado (P1–P4)", "8.00%", "11.68%–21.93%", "19.68%–29.93%", "$1,461.00M", "$1,134.70M", "$0.00", "Suficiente"),
  ),
  titulo: "Comparativo ejecutivo de los cinco esquemas de financiamiento (MXN)",
  fuente: "Elaboración propia con base en el modelo actuarial de OLS. Nota: Las sumas de porcentajes individuales pueden diferir en ±0.01 pp respecto al total GAP (27.0658%) por redondeo a dos decimales.",
  anchos: (1.72fr, 0.68fr, 0.92fr, 0.92fr, 0.95fr, 0.95fr, 1.25fr, 1.18fr),
  alineacion: (x, y) => if x == 0 or x == 7 { left } else { right },
  filas_alerta: (0,),
  tamano: 7.5pt,
  espaciado: (x: 4pt, y: 4.5pt),
) <tab_comparacion_esquemas>

#grafico(
  "imagenes/01_resumen_ejecutivo/comparacion_trayectorias_reserva.png",
  titulo: "Comparación de trayectorias de reserva matemática (2026–2126)",
  alt: "Trayectorias comparadas de la reserva matemática para el esquema vigente y las propuestas GAP nivelado y GAP escalonado",
  fuente: "Elaboración propia con base en las proyecciones del modelo actuarial de OLS.",
  ancho: 96%,
) <fig_comp_trayectorias>

#nota(
  titulo: "Nota sobre respaldo de cálculo y referencias al Excel",
  tipo: "info",
  contenido: [
    Todos los valores, series anuales y cédulas individuales de este informe se encuentran respaldados íntegramente en el libro de cálculo `valuacion_actuarial_OLS_final.xlsx` y en el cuaderno técnico en Python `proyecto.ipynb`. Para mantener una lectura ejecutiva sin ruido técnico, las citas en superíndice (`[1]`–`[8]`) enlazan directamente con la lista numerada de ubicaciones exactas del Excel en el #link(<anexo_iii>)[Anexo III].
  ],
)

// ============================================================================
// 2. ANTECEDENTES Y OBJETIVOS DEL ESTUDIO
// ============================================================================
= Antecedentes y objetivos del estudio

== Contexto corporativo y alcance diagnóstico

*Operadora Logística del Sureste (OLS)* es una empresa consolidada en la distribución regional de mercancías que atraviesa actualmente un proceso de auditoría financiera externa previo a una potencial fusión corporativa. Como parte de la revisión de pasivos contingentes exigida antes de cerrar la operación, la Dirección General solicitó una valuación actuarial independiente de los compromisos asumidos en su contrato colectivo en materia de pensiones por jubilación y primas quinquenales de antigüedad.

El estudio corresponde a la etapa de diagnóstico y estructuración financiera del plan privado de pensiones: evalúa si las prestaciones complementarias al *Instituto Mexicano del Seguro Social (IMSS)* y su cuota actual del `20.00%` resultan viables frente a la maduración futura de la plantilla, y plantea alternativas concretas de saneamiento.

La fecha focal de valuación es el *31 de diciembre de 2026*#ref_nota(1). Se parte de información censal extraída al `31 de octubre de 2026`, debidamente actualizada dos meses al cierre de año, y se proyecta un horizonte de *100 años (2026–2126)* a *grupo abierto*, conservando constantes las `327` plazas activas mediante la contratación anual de nuevo personal de reemplazo.

== Objetivo general

Determinar el balance actuarial, los años de suficiencia de la reserva constituida (`$10.50M MXN`) y las tasas de contribución de equilibrio para el plan complementario de pensiones y primas quinquenales de antigüedad de *Operadora Logística del Sureste (OLS)* al *31 de diciembre de 2026*, dotando a la Dirección General y al equipo auditor de un diagnóstico claro y de alternativas sostenibles de financiamiento.

== Objetivos específicos

1. *Caracterizar la población evaluada:* auditar las bases de personal activo (`327` trabajadores), personal pensionado (`14` beneficiarios) y probabilidades demográficas de salida#ref_nota(2).
2. *Proyectar flujos y retiros a 100 años:* estimar año con año la masa salarial, las jubilaciones esperadas con derecho a pensión y los egresos por pensiones y primas quinquenales#ref_nota(3)#ref_nota(4).
3. *Elaborar el Balance Actuarial (Anexo I) y calcular el GAP:* contrastar los activos actuariales contra las obligaciones futuras al `31/12/2026` y determinar la Prima Media General requerida#ref_nota(6).
4. *Medir los años de suficiencia del esquema vigente:* identificar el año exacto en que se agota el fondo bajo las condiciones actuales del `20.00%`#ref_nota(7).
5. *Diseñar esquemas de financiamiento y mejoras al programa:* evaluar tres variantes del método `GAP` nivelado y una propuesta de `GAP Escalonado` a cuatro periodos, junto con un análisis de sensibilidad y opciones estratégicas de mejora para trabajadores y empresa#ref_nota(8).

// ============================================================================
// 3. CARACTERÍSTICAS DE LAS PRESTACIONES EVALUADAS
// ============================================================================
= Características de las prestaciones evaluadas

De acuerdo con los términos del contrato colectivo de OLS @ols2026, el esquema evaluado constituye un *Plan de Beneficio Definido (BD)* complementario al IMSS. En un plan de beneficio definido, el monto futuro de la prestación queda comprometido de antemano en función del salario y la antigüedad del trabajador, de modo que *la empresa patrocinadora asume el riesgo financiero y demográfico* de contar con recursos suficientes para cubrir los pagos prometidos.

== Pensión complementaria por jubilación

El plan otorga una pensión mensual vitalicia complementaria a todo trabajador activo que cumpla simultáneamente dos condiciones#ref_nota(1):

- *Edad reglamentaria de retiro:* `65` años cumplidos, causando baja el *31 de diciembre* del año calendario en que alcanza dicha edad.
- *Antigüedad mínima de servicio:* al menos `15` años continuos laborando en OLS al momento del retiro. Quienes causen baja previa por renuncia, invalidez o fallecimiento no generan derecho a pensión dentro del plan.
- *Cálculo y actualización:* la pensión mensual inicial equivale al promedio aritmético de los *últimos 60 salarios mensuales* (cinco años calendario previos al retiro). Su pago comienza en enero del año siguiente a la baja, se liquida a mes vencido y crece `2.50%` cada año a partir del segundo año de cobro.

== Primas quinquenales de antigüedad

Adicionalmente a la pensión, OLS paga una *prima de antigüedad* cada cinco años completos de servicio (`5, 10, 15, 20, ...` años) mientras el colaborador continúe activo:

- *Escala progresiva:* `2` salarios mensuales vigentes al cumplir `5` años de antigüedad, `4` salarios mensuales al cumplir `10` años, y un *tope máximo de `6` salarios mensuales* al alcanzar `15` años y en cada aniversario quinquenal posterior.
- *Sin pagos proporcionales:* si un colaborador causa baja antes de completar su siguiente múltiplo de cinco años, no se genera pago proporcional por fracción de quinquenio.

== Régimen vigente de aportaciones y diseño del plan

El fondo inicia al `31/12/2026` con una *reserva constituida de `$10,500,000.00 MXN`* y recibe aportaciones ordinarias del *20.00%* sobre la nómina activa total: *8.00%* a cargo de OLS y *12.00%* retenido a los colaboradores participantes#ref_nota(1). La @tab_diseno_plan resume las diez características contractuales del plan.

#tabla(
  encabezados: ("Elemento de diseño", "Especificación contractual en OLS"),
  filas: (
    ("Tipo de plan y población", "Plan de Beneficio Definido (BD) · 327 activos y 14 pensionados"),
    ("Requisitos de elegibilidad", "65 años de edad y mínimo 15 años continuos de servicio al retiro"),
    ("Compensación base", "Salario base mensual registrado en nómina (actualizado al 31/12/2026)"),
    ("Sueldo pensionable", "Promedio aritmético de los últimos 60 salarios mensuales"),
    ("Servicios pensionables", "Años continuos laborados desde la fecha de ingreso hasta el retiro"),
    ("Monto del beneficio", "100% del sueldo pensionable + primas quinquenales de 2, 4 y hasta 6 meses"),
    ("Formas y plazo de pago", "Renta vitalicia mensual para pensión y pago único quinquenal para prima"),
    ("Fechas y condiciones de retiro", "Retiro al 31 de diciembre del año en que cumple 65 años"),
    ("Beneficios adicionales", "Sin prestación adicional por muerte o invalidez en activo"),
    ("Financiamiento vigente", "Reserva inicial $10.50M + 8.00% patrón + 12.00% trabajador (20.00% total)"),
  ),
  titulo: "Resumen de las características contractuales del plan complementario de OLS",
  fuente: "Contrato Colectivo de Trabajo y parámetros contractuales de OLS.",
  anchos: (1.5fr, 3.0fr),
  alineacion: left,
  tamano: 8.5pt,
) <tab_diseno_plan>

// ============================================================================
// 4. INFORMACIÓN UTILIZADA EN EL ESTUDIO Y ESTADÍSTICA DEL CENSO
// ============================================================================
= Información utilizada en el estudio y estadística del censo

== Bases de datos originales y rangos observados

La Dirección de Recursos Humanos proporcionó tres archivos fuente con corte original al `31 de octubre de 2026`, procesados íntegramente en el modelo computacional (`proyecto.ipynb`) y resumidos sin volcar registros individuales innecesarios#ref_nota(2):

- *`nomina.csv` (`327` trabajadores activos):* registra edad, género, categoría laboral (*Analista*, *Gerente* o *Director*), fecha de ingreso y salario base mensual. Las edades oscilan entre `21` y `55` años, la antigüedad entre `0` y `10` años y el salario mensual entre `$18,002.00` y `$36,890.00` MXN (nómina mensual inicial de `$6,497,170.00` MXN).
- *`pensiones.csv` (`14` pensionados en curso de pago):* registra género, puesto previo, fechas de alta y nacimiento y pensión mensual vigente. Las edades van de `87` a `97` años y las pensiones mensuales de `$18,150.00` a `$36,000.00` MXN (nómina de retiro inicial de `$292,100.00` MXN).
- *`demograficos.csv` (`111` edades, de `0` a `110` años):* contiene las probabilidades anuales estándar de mortalidad por sexo, renuncia voluntaria, invalidez y jubilación empleadas en la proyección mensual.

#tabla(
  encabezados: ("Base de datos", "Registros", "Rango de edad", "Rango antigüedad / contenido", "Rango monto mensual (31/10)", "Uso en la valuación"),
  filas: (
    ("nomina.csv", "327", "21 – 55 años", "Antigüedad 0 – 10 años", "$18,002.00 – $36,890.00", "Censo de trabajadores activos"),
    ("pensiones.csv", "14", "87 – 97 años", "Antigüedad estimada al retiro: 41 – 44 años (fecha de alta: 1953 – 1961)", "$18,150.00 – $36,000.00", "Padrón de pensionados vigentes"),
    ("demograficos.csv", "111", "0 – 110 años", "Mortalidad H/M, renuncia e invalidez", "Tasas anuales unitarias", "Tabla demográfica base"),
  ),
  titulo: "Resumen de las bases de datos utilizadas en el estudio y sus rangos",
  fuente: "Bases censales y tabla demográfica proporcionadas por OLS.",
  anchos: (1.0fr, 0.55fr, 0.85fr, 1.45fr, 1.25fr, 1.25fr),
  alineacion: (x, y) => if x == 1 { right } else { left },
  tamano: 8.1pt,
  espaciado: (x: 5.5pt, y: 5.5pt),
) <tab_rangos_bd>

== Validación, limpieza y homologación temporal al 31/12/2026

Previo a la corrida de proyección en `proyecto.ipynb`, las bases pasaron por cuatro controles y definiciones de calidad:

1. *Integridad y consistencia:* se confirmó la ausencia de duplicados, campos faltantes, sueldos nulos o fechas incoherentes entre nacimiento e ingreso.
2. *Separación operativa:* se aislaron los `327` activos de los `14` pensionados para aplicar crecimiento salarial y rotación únicamente al personal activo, y mortalidad e incremento de pensiones al personal retirado.
3. *Homologación temporal de 2 meses (`31/10/2026` al `31/12/2026`):* debido a que los censos se extrajeron al cierre de octubre y la valuación es al cierre de diciembre, los sueldos activos se actualizaron por la fracción proporcional de dos meses conforme al `3.50%` anual y las pensiones vigentes conforme al `2.50%` anual. Con este ajuste, la nómina mensual de activos queda en `$6,534,528.98` MXN y la nómina mensual de pensionados en `$293,304.60` MXN#ref_nota(5). Tras dicha homologación al `31/12/2026`, el incremento salarial anual del `3.50%` correspondiente al ejercicio `2027` se aplica a partir del `1 de enero de 2027`.
4. *Convenciones censales de antigüedad:* para fines de estadística descriptiva del censo activo (antigüedad promedio de `5.26` años, rango `0–10` años), la antigüedad se reporta como diferencia de años calendario (`2026 - año de alta`). En cambio, para verificar la elegibilidad contractual a pensión al retiro (`15` años mínimos de servicio) y el calendario de primas quinquenales, el motor computacional evalúa con precisión meses exactos desde la fecha de ingreso. En los `14` pensionados vigentes, las fechas de alta (`1953–1961`) implican una antigüedad estimada al retiro a los `65` años de `41` a `44` años (`65–73` años transcurridos desde la contratación hasta `2026`).

// ============================================================================
// 5. HIPÓTESIS ACTUARIALES Y JUSTIFICACIÓN
// ============================================================================
= Hipótesis actuariales y justificación

== Hipótesis financieras y diferenciales reales

Las tasas financieras proporcionadas por OLS#ref_nota(1) se aplican de manera consistente a lo largo del horizonte de 100 años. A continuación se define la notación de cada parámetro antes de utilizarlo en el resto del informe:

- *Tasa de interés técnico (`i = 4.00%` anual):* representa el rendimiento nominal esperado a largo plazo de un portafolio conservador para inversiones de pensiones, y sirve también como tasa de descuento para expresar los pagos futuros a valor de hoy.
- *Tasa de incremento salarial (`g = 3.50%` anual):* crecimiento esperado del sueldo base por año calendario; una vez actualizados los sueldos dos meses al `31/12/2026`, el incremento anual de `2027` entra en vigor el `1 de enero de 2027` y así sucesivamente cada ejercicio. Al restarla de la tasa técnica (`i - g`), resulta un *margen real positivo de `+0.50` puntos porcentuales (`pp`)* —equivalente a *`+50` puntos base (`pb`, donde `100 pb` equivalen a `1.00 pp`)*—, lo cual evita distorsiones por tasas reales nulas o negativas en horizontes centenarios.
- *Tasa de incremento a pensiones (`b = 2.50%` anual):* actualización anual aplicable a los pagos de pensión en curso. Es `1.00 pp` menor que el incremento salarial y mantiene un margen real favorable de `+1.50 pp` (`+150 pb`) respecto al rendimiento técnico del fondo (`i - b`).

#tabla(
  encabezados: ("Parámetro / Hipótesis", "Valor adoptado"),
  filas: (
    ("Fecha focal de valuación", "31 de diciembre de 2026"),
    ("Fecha de extracción censal", "31 de octubre de 2026 (actualizada 2 meses al cierre)"),
    ("Horizonte de proyección (Grupo Abierto)", "100 años (2026–2126)"),
    ("Edad reglamentaria y antigüedad mínima", "65 años de edad / 15 años continuos de servicio"),
    ("Tasa de interés técnico / descuento anual (i)", "4.00%"),
    ("Incremento salarial anual (g)", "3.50%"),
    ("Incremento anual de pensiones (b)", "2.50%"),
    ("Reserva inicial constituida", "$10,500,000.00 MXN"),
    ("Aportación vigente (Empresa / Trabajador / Total)", "8.00% / 12.00% / 20.00%"),
  ),
  titulo: "Hipótesis financieras y parámetros contractuales de la valuación",
  fuente: "Parámetros contractuales e hipótesis actuariales acordadas con OLS.",
  anchos: (2.4fr, 2.0fr),
  alineacion: left,
  tamano: 8.5pt,
) <tab_parametros_generales>

== Hipótesis demográficas y justificación de los factores de salida

Para proyectar mes con mes la permanencia del personal activo hasta alcanzar la edad de jubilación, el modelo combina las probabilidades anuales de mortalidad (diferenciada para mujeres y hombres), invalidez y renuncia voluntaria contenidas en `demograficos.csv`. A partir de los `65` años —y para los `14` pensionados vigentes— la única causa de salida considerada es la mortalidad. El detalle matemático de las tasas compuestas mensuales se documenta directamente en el cuaderno técnico `proyecto.ipynb`.

*Justificación ejecutiva del ajuste por puesto laboral.* La tabla demográfica estándar asume una tasa única de renuncia para toda la organización, lo cual no refleja la realidad operativa de una empresa de logística regional: subestima la rotación del personal operativo de entrada y sobrestima la movilidad en cargos directivos. Por ello, respecto a la tabla base original, se incorporaron *factores de ponderación sobre la rotación voluntaria* diferenciados por categoría#ref_nota(1):

- *Analista (factor `1.25`, variación `+25.0%`):* los `280` colaboradores operativos y administrativos presentan mayor movilidad laboral; incrementar su rotación esperada refleja con mayor realismo que una fracción menor logrará reunir simultáneamente `65` años de edad y `15` años continuos en la empresa.
- *Gerente (factor `0.75`, variación `-25.0%`):* los `35` mandos medios cuentan con planes de carrera y compensación competitiva que reducen su rotación en una cuarta parte frente al estándar neutro.
- *Director (factor `0.40`, variación `-60.0%`):* los `12` directivos muestran elevada permanencia y alto costo de reemplazo; al rotar `60%` menos que el promedio estándar, tienen alta probabilidad de devengar tanto las primas quinquenales de 6 salarios como pensiones calculadas sobre los tabuladores más altos.

#tabla(
  encabezados: ("Categoría laboral", "Factor de salida", "Variación vs. tabla base", "Efecto en el modelo", "Plazas"),
  filas: (
    ("Analista", "1.25", "+25.0%", "25% más rotación voluntaria antes de los 65 años", "280"),
    ("Gerente", "0.75", "-25.0%", "25% menos rotación voluntaria antes de los 65 años", "35"),
    ("Director", "0.40", "-60.0%", "60% menos rotación voluntaria antes de los 65 años", "12"),
  ),
  titulo: "Factores de ponderación de salida por categoría laboral",
  fuente: "Ajuste demográfico adoptado por Consultoría EME sobre tabla base de OLS.",
  anchos: (1.0fr, 0.85fr, 1.0fr, 2.15fr, 0.55fr),
  alineacion: (x, y) => if x in (1, 2, 4) { right } else { left },
  tamano: 8.4pt,
) <tab_factores_salida>

== Hipótesis de retiro y perfiles del esquema de reemplazo

Bajo el criterio de *grupo abierto*, cada plaza que queda vacante en un año por renuncia, fallecimiento, invalidez o jubilación se cubre al inicio del año siguiente con un nuevo ingreso que mantiene estable la plantilla operativa en *327 colaboradores*. La @tab_modelos_reemplazo compara los perfiles tipo de contratación futura frente al promedio real del censo vigente actualizado al cierre de `2026`#ref_nota(1).

#tabla(
  encabezados: ("Categoría", "Plazas", "Edad prom. censo", "Sal. prom. 31/12", "Sexo modelo", "Edad ingreso", "Sal. mod. 31/10", "Sal. mod. 31/12"),
  filas: (
    ("Analista", "280", "38.33", "$19,099.42", "Femenino", "32", "$19,000.00", "$19,109.25"),
    ("Gerente", "35", "35.60", "$21,573.42", "Femenino", "31", "$21,000.00", "$21,120.75"),
    ("Director", "12", "37.92", "$35,968.39", "Masculino", "35", "$35,000.00", "$35,201.25"),
  ),
  titulo: "Perfiles de empleado modelo para reemplazos futuros vs. censo activo",
  fuente: "Perfiles de reemplazo definidos en el modelo actuarial de OLS.",
  anchos: (0.85fr, 0.55fr, 0.9fr, 1.0fr, 0.85fr, 0.75fr, 0.95fr, 0.95fr),
  alineacion: (x, y) => if x in (0, 4) { left } else { right },
  tamano: 8.1pt,
  espaciado: (x: 5.5pt, y: 5.5pt),
) <tab_modelos_reemplazo>

Al ingresar entre los `31` y `35` años, las generaciones de reemplazo disponen de al menos `30` años potenciales de carrera antes de cumplir `65`, por lo que devengan íntegramente las primas quinquenales progresivas y la pensión vitalicia al retiro#ref_nota(5).

// ============================================================================
// 6. METODOLOGÍA EMPLEADA
// ============================================================================
= Metodología empleada

== Arquitectura de proyección y valoración en dos etapas

Para asegurar precisión demográfica y al mismo tiempo facilitar la auditoría financiera de cada resultado, el cálculo se estructuró en dos capas complementarias:

1. *Motor demográfico-actuarial mensual (`proyecto.ipynb`):* simula mes a mes durante los `1,200` meses (`100` años) la permanencia activa y en retiro tanto de los `341` integrantes iniciales (*Generación Actual*, `G1`) como de las `100` cohortes anuales de reemplazo (*Nuevas Generaciones*, `G2`). Evalúa exactamente los cumpleaños, aniversarios de quinquenio y promedios de los últimos `60` salarios al momento de cumplir requisitos de pensión, exportando las series anuales consolidadas y los archivos `.csv` de respaldo en `resultado/`#ref_nota(4).
2. *Modelo financiero y de reservas (`valuacion_actuarial_OLS_final.xlsx`):* toma los flujos anuales consolidados, los descuenta a la fecha focal del `31/12/2026` utilizando la tasa técnica (`4.00%`), integra el Balance Actuarial (Anexo I) y evalúa mediante fórmulas financieras dinámicas tanto el modelo vigente como las alternativas de financiamiento sostenible#ref_nota(6)#ref_nota(8).

*Lógica de decrementos múltiples y método de la diagonal para reemplazos.* Durante la etapa activa (antes de los `65` años), cada colaborador está expuesto simultáneamente a tres causas independientes de salida: mortalidad, renuncia voluntaria (ajustada por categoría) e invalidez. Bajo el principio de independencia de causas, la probabilidad de permanecer activo un año completo equivale al producto de las probabilidades de no salir por ninguna de esas tres vías, y se distribuye mensualmente de forma uniforme para conservar exactamente la supervivencia anual. Para sostener el supuesto de *grupo abierto* con `327` plazas constantes, el modelo aplica el *método de la diagonal*: al cierre de cada año calendario se compara la plantilla objetivo de cada puesto con la suma de los trabajadores vigentes sobrevivientes más los reemplazos contratados en años previos, y la brecha resultante define el tamaño de la nueva cohorte contratada al inicio del ejercicio siguiente, la cual evoluciona a lo largo de su propia diagonal de supervivencia hasta la jubilación y el retiro#ref_nota(5).

== Principios de equilibrio actuarial y evolución de la reserva

Sin recurrir a desarrollos algebraicos extensos —los cuales se documentan íntegramente en el cuaderno técnico `proyecto.ipynb`—, la valoración financiera descansa en cuatro conceptos directos:

- *Valor Presente (`VP`):* equivale a traer a dinero de hoy (`31/12/2026`) todos los sueldos y beneficios proyectados a lo largo de los `100` años descontándolos a la tasa técnica del `4.00%` anual. Permite comparar ingresos y compromisos futuros en una misma fecha.
- *Prima Media General (`GAP`):* es el porcentaje único y constante sobre la nómina que, sumado a la reserva inicial ya constituida (`$10.50M`), iguala exactamente el valor presente de los ingresos con el valor presente de todos los beneficios futuros al cierre de `2126`. Si se calcula por separado para cada cohorte, se obtiene la prima promedio individual de la generación actual (`AP1`) y la de las nuevas generaciones (`AP2`).
- *GAP Escalonado:* en lugar de cobrar un porcentaje fijo desde el primer día, aplica una tasa inicial más baja durante los primeros nueve años de aportación efectiva (`2027–2035`, periodo de control `2026–2035`) que aumenta `+15%` proporcional en cada uno de los cuatro periodos de control, logrando igualmente el equilibrio exacto en `2126`.
- *Evolución anual de la reserva matemática:* al cierre de cada año, el saldo del fondo se obtiene sumando al saldo del año anterior los intereses ganados al `4.00%` anual más las aportaciones recibidas del periodo, y restando las pensiones y primas quinquenales efectivamente pagadas ese año. Cuando la reserva cae por debajo de cero, el fondo entra en insuficiencia financiera.

=== Conciliación de bases de descuento: flujo mensual (Python) vs. flujo anual al cierre (Excel y Balance)

Con el propósito de garantizar trazabilidad total ante auditoría, conviene distinguir explícitamente las dos bases de descuento presentes en los anexos técnicos#ref_nota(4)#ref_nota(6):

- En el cuaderno de cálculo (`proyecto.ipynb`) y en las hojas individuales (`Detalle_Gen_Actual` y `Detalle_Reemplazo`), los flujos se proyectan y descuentan *mensualmente* desde el mes exacto de pago (`v_m = (1 + i)^(-m/12)`) para capturar con máxima precisión los cumpleaños, los aniversarios quinquenales y los promedios salariales de 60 meses.
- En el Balance Actuarial (Anexo I), la determinación del `GAP` y la proyección de reservas en Excel (`GAP_y_Balance` y hojas de reserva), los flujos anuales consolidados se descuentan *al cierre de cada año* (`v_t = (1 + i)^(-t)`). Esta convención es indispensable para mantener *equivalencia matemática exacta* con la ecuación discreta anual de la reserva matemática ($R_t = R_(t-1)(1+i) + A_t - B_t$), asegurando que bajo las propuestas `GAP` y `GAP Escalonado` la reserva cierre exactamente en `$0.00` en `2126`.

La @tab_conciliacion_vp concilia ambas bases: la diferencia operativa en el `GAP` es de apenas `-0.08 pp` (`-8.3 pb`) y no modifica en modo alguno el diagnóstico de insuficiencia del esquema vigente.

#tabla(
  encabezados: ("Base de descuento", "VP Salarios", "VP Beneficios", "GAP requerido", "Déficit vigente (20%)"),
  filas: (
    ("Base mensual exacta (Python, v_m)", "$6,553.88M", "$1,778.92M", "26.98%", "-$457.64M"),
    ("Base anual al cierre (Balance / Excel, v_t)", "$6,434.94M", "$1,752.17M", "27.07%", "-$454.68M"),
    ("Diferencia (Mensual − Anual)", "+$118.93M", "+$26.75M", "-0.08 pp", "-$2.96M"),
  ),
  titulo: "Conciliación entre base de descuento mensual (Python) y base anual al cierre (Excel / Balance)",
  fuente: "Conciliación metodológica entre proyecto.ipynb y las hojas Resumen_Flujos / GAP_y_Balance.",
  anchos: (1.85fr, 0.95fr, 0.95fr, 0.85fr, 1.05fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (1,),
  tamano: 8.2pt,
  espaciado: (x: 5.5pt, y: 5pt),
) <tab_conciliacion_vp>

== Vínculo contable con la NIF D-3 y el Método de Costeo Unitario Proyectado (MCUP)

En México, el reconocimiento contable anual de las obligaciones laborales por beneficios definidos en los estados financieros se rige por la *Norma de Información Financiera D-3 (`NIF D-3`)* @nif_d3, la cual establece como método obligatorio el *Método de Costeo Unitario Proyectado (`MCUP`)* —también denominado *Método de Crédito Unitario Proyectado* en la práctica contable y normativa internacional.

El `MCUP` concibe cada año de servicio laboral como generador de una unidad adicional e independiente del derecho al beneficio final. Para valuar a cada trabajador activo, el método primero *proyecta su salario hasta la edad estimada de retiro* incorporando la tasa esperada de crecimiento salarial (`3.50%`), calcula la pensión o prima total que correspondería al cumplir los requisitos contractuales y *distribuye linealmente ese beneficio proyectado entre todos los años de servicio* desde la fecha de ingreso hasta la jubilación. A continuación, descuenta cada unidad anual al presente considerando la tasa de interés técnico y las probabilidades de permanencia (mortalidad, rotación e invalidez).

Bajo esta lógica, el `MCUP` separa el compromiso del plan en dos magnitudes contables fundamentales: la *Obligación por Beneficios Definidos (`OBD`)*, que representa el valor presente de las unidades de beneficio ya devengadas por el *servicio pasado* acumulado hasta la fecha de valuación, y el *Costo Laboral del Servicio Actual (`CLSA`)*, que mide el valor presente de la unidad adicional que se devengará durante el ejercicio siguiente. Dado que el `MCUP` opera sobre un *grupo cerrado* (únicamente la plantilla existente, sin futuras contrataciones ni cuotas futuras), resulta ideal para el registro contable anual en el balance general, pero insuficiente por sí solo para dictaminar la viabilidad financiera centenaria de un fondo ante una fusión. Por ello, este estudio complementa el marco conceptual del `MCUP` con el *Balance Actuarial a grupo abierto* (`Anexo I`), la *Prima Media General (`GAP`)* y el *GAP Escalonado*, que integran la capacidad contributiva futura y los reemplazos; una vez concretada la fusión, OLS deberá emitir adicionalmente su valuación contable cerrada anual conforme a `NIF D-3`.

// ============================================================================
// 7. RESULTADOS DE LA VALUACIÓN ACTUARIAL
// ============================================================================
= Resultados de la valuación actuarial

== Datos generales del censo

Al *31 de diciembre de 2026*, la población total valuada suma *341 participantes*: `327` colaboradores activos y `14` pensionados en curso de pago#ref_nota(2). En el grupo activo predomina el género femenino (`62.08%`), con una edad promedio joven (`38.02` años) y baja antigüedad promedio (`5.26` años). En contraste, los `14` pensionados vigentes promedian `91.43` años de edad, lo que genera egresos inmediatos al inicio del estudio pero una rápida disminución natural durante las primeras dos décadas.

#tabla(
  encabezados: ("Concepto", "Activos", "Pensionados", "Total / Consolidado"),
  filas: (
    ("Número de participantes", "327", "14", "341"),
    ("Participantes mujeres", "203", "8", "211"),
    ("Participantes hombres", "124", "6", "130"),
    ("Edad promedio al 31/12/2026 (años)", "38.02", "91.43", "40.21"),
    ("Rango de edad al 31/12/2026 (años)", "21 – 55", "87 – 97", "21 – 97"),
    ("Antigüedad promedio en activo (años)", "5.26", "—", "5.26"),
    ("Salario / pensión mensual prom. (31/10)", "$19,869.02", "$20,864.29", "$19,909.88"),
    ("Nómina / pensiones mensuales (31/10)", "$6,497,170.00", "$292,100.00", "$6,789,270.00"),
    ("Masa mensual actualizada al 31/12/2026", "$6,534,528.98", "$293,304.60", "$6,827,833.58"),
    ("Masa anualizada base al 31/12/2026 (×12)", "$78,414,347.81", "$3,519,655.15", "$81,934,002.96"),
  ),
  titulo: "Resultados — Datos generales del censo al 31/12/2026",
  fuente: "Censo de personal OLS actualizado al 31/12/2026.",
  anchos: (2.3fr, 0.9fr, 0.9fr, 1.15fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (9,),
  tamano: 8.5pt,
  espaciado: (x: 7pt, y: 5.5pt),
) <tab_datos_generales>

En la estructura por puestos (@tab_ocupacion), los *Analistas* concentran el `85.63%` de las plazas y el `81.84%` de la nómina mensual, mientras que los `12` *Directores* (`3.67%` del personal) perciben el salario promedio más elevado (`$35,762.75` mensuales al corte).

#tabla(
  encabezados: ("Ocupación", "Participantes", "% Plantilla", "Edad prom.", "Antig. prom.", "Sal. prom. (31/10)", "Nómina mensual (31/10)"),
  filas: (
    ("Analista", "280", "85.63%", "38.33", "5.28", "$18,990.23", "$5,317,264.00"),
    ("Gerente", "35", "10.70%", "35.60", "4.97", "$21,450.09", "$750,753.00"),
    ("Director", "12", "3.67%", "37.92", "5.75", "$35,762.75", "$429,153.00"),
    ("Total", "327", "100.00%", "38.02", "5.26", "$19,869.02", "$6,497,170.00"),
  ),
  titulo: "Población activa por ocupación (censo original al 31/10/2026)",
  fuente: "Censo de personal activo proporcionado por OLS.",
  anchos: (0.9fr, 0.85fr, 0.8fr, 0.75fr, 0.8fr, 1.1fr, 1.25fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (3,),
  tamano: 8.3pt,
  espaciado: (x: 6pt, y: 5.5pt),
) <tab_ocupacion>

La @tab_pensionados detalla el padrón de los `14` beneficiarios actualmente en curso de pago (`10` ex-Analistas, `3` ex-Gerentes y `1` ex-Director), cuya nómina de retiro asciende a `$293,304.60` MXN mensuales al cierre de `2026`#ref_nota(5).

#tabla(
  encabezados: ("ID Empleado", "Género", "Ocupación", "Edad (31/12/2026)", "Pensión mensual act. (31/12)"),
  filas: (
    ("PEN-004", "Femenino", "Analista", "92", "$19,279.18"),
    ("PEN-005", "Masculino", "Gerente", "95", "$22,894.03"),
    ("PEN-007", "Masculino", "Director", "97", "$36,148.46"),
    ("PEN-010", "Femenino", "Analista", "90", "$18,375.47"),
    ("PEN-016", "Femenino", "Analista", "87", "$18,224.85"),
    ("PEN-021", "Masculino", "Analista", "91", "$19,178.77"),
    ("PEN-022", "Femenino", "Gerente", "92", "$21,789.49"),
    ("PEN-023", "Masculino", "Analista", "96", "$18,576.29"),
    ("PEN-024", "Femenino", "Analista", "88", "$19,731.03"),
    ("PEN-025", "Masculino", "Gerente", "92", "$22,592.79"),
    ("PEN-026", "Femenino", "Analista", "94", "$18,827.32"),
    ("PEN-027", "Masculino", "Analista", "89", "$19,379.59"),
    ("PEN-028", "Femenino", "Analista", "87", "$18,275.06"),
    ("PEN-030", "Femenino", "Analista", "90", "$20,032.27"),
    ("Total (14 pensionados)", "", "", "Prom. 91.43", "$293,304.60"),
  ),
  titulo: "Padrón de pensionados en curso de pago (actualizado al 31/12/2026)",
  fuente: "Padrón de pensionados de OLS actualizado al 31/12/2026.",
  anchos: (1.2fr, 0.9fr, 0.9fr, 1.0fr, 1.4fr),
  alineacion: (x, y) => if x in (0, 1, 2) { left } else { right },
  filas_total: (14,),
  tamano: 8.1pt,
  espaciado: (x: 6pt, y: 4.5pt),
) <tab_pensionados>

== Distribución de la población

La distribución por edades explica el calendario futuro de pagos de OLS: el `71.56%` de la plantilla activa (`234` personas) tiene entre `30` y `49` años y no existe ningún trabajador con `60` años o más (@tab_edad_activos). En consecuencia, durante los primeros nueve años (`2027–2035`) no ocurre ninguna jubilación nueva, lo cual permite acumular reservas iniciales pero resulta insuficiente para sostener la ola de retiros de las décadas posteriores.

#tabla(
  encabezados: ("Rango de edad (años)", "Mujeres", "Hombres", "Total", "% del total"),
  filas: (
    ("Menos de 30", "38", "20", "58", "17.74%"),
    ("30 a 39", "82", "47", "129", "39.45%"),
    ("40 a 49", "62", "43", "105", "32.11%"),
    ("50 a 59", "21", "14", "35", "10.70%"),
    ("60 o más", "0", "0", "0", "0.00%"),
    ("Total", "203", "124", "327", "100.00%"),
  ),
  titulo: "Distribución de trabajadores activos por rango de edad y género",
  fuente: "Censo de trabajadores activos de OLS al 31/12/2026.",
  anchos: (1.5fr, 0.8fr, 0.8fr, 0.8fr, 0.9fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (5,),
  tamano: 8.5pt,
) <tab_edad_activos>

#grafico(
  "imagenes/07_resultados/activos_edad_genero.png",
  titulo: "Distribución de trabajadores activos por edad y género (n = 327)",
  alt: "Barras agrupadas de trabajadores activos por rango de edad y género",
  fuente: "Elaboración propia con base en el censo activo de OLS.",
  ancho: 88%,
) <fig_activos_edad>

#grafico(
  "imagenes/07_resultados/pensionados_edad_genero.png",
  titulo: "Distribución de pensionados en curso de pago por edad y género (n = 14)",
  alt: "Barras agrupadas de pensionados vigentes por rango de edad y género",
  fuente: "Elaboración propia con base en el padrón de pensionados de OLS.",
  ancho: 84%,
) <fig_pensionados_edad>

#grafico(
  "imagenes/07_resultados/activos_ocupacion.png",
  titulo: "Distribución de trabajadores activos por categoría ocupacional",
  alt: "Barras horizontales de colaboradores activos por categoría ocupacional",
  fuente: "Elaboración propia con base en el censo activo de OLS.",
  ancho: 86%,
) <fig_activos_ocupacion>

A lo largo de los `100` años bajo el esquema de grupo abierto (@fig_evolucion_demografica), la plantilla inicial activa va egresando de forma paulatina hasta extinguirse cerca de `2070`, siendo sustituida continuamente por las generaciones de reemplazo para sostener constantes las `327` plazas activas. En contrapartida, el número esperado de pensionados vivos crece desde un mínimo cercano a `3` personas en `2036` hasta estabilizarse por encima de `125` pensionados simultáneos desde `2100` (`125.38` en `2126`, equivalente a `0.38` retirados por cada trabajador activo)#ref_nota(4).

#grafico(
  "imagenes/07_resultados/evolucion_demografica.png",
  titulo: "Evolución demográfica proyectada del plan a grupo abierto (2026–2126)",
  alt: "Líneas de activos y retirados esperados para generación actual y cohortes de reemplazo",
  fuente: "Elaboración propia con base en la proyección demográfica a grupo abierto.",
  ancho: 92%,
) <fig_evolucion_demografica>

== Jubilaciones esperadas por año

El número esperado de nuevas jubilaciones por año suma las probabilidades de que cada trabajador alcance simultáneamente los `65` años de edad y al menos `15` años de servicio#ref_nota(3).

#indicadores(
  indicador("Total jubilaciones (100 años)", "412.44", detalle: "Acumulado 2026–2126", tamano_valor: 15pt),
  indicador("Generación actual (G1)", "105.22", detalle: "25.51% del total de retiros", tamano_valor: 15pt),
  indicador("Reemplazos (G2)", "307.22", detalle: "74.49% del total de retiros", tamano_valor: 15pt),
  indicador("Año pico de retiros", "2047 (8.01)", detalle: "Máxima concentración anual", destacado: true, tamano_valor: 15pt),
)

El horizonte proyectado distingue tres etapas claras (@tab_jubilaciones y @fig_jubilaciones_anuales): un *periodo inicial sin retiros (`2026–2035`)* porque la edad máxima actual es de `55` años; la *oleada de la generación actual (`2036–2070`)*, que alcanza un pico anual máximo de `8.01` retiros esperados en `2047`; y el *relevo generacional (`2056–2126`)*, donde las cohortes de reemplazo comienzan a jubilarse y estabilizan la tasa en torno a `4.5` retiros anuales hasta acumular `412.44` jubilaciones en todo el siglo.

#tabla(
  encabezados: ("Periodo", "Generación actual (G1)", "Reemplazos (G2)", "Total esperado", "% del total"),
  filas: (
    ("2027 – 2031", "0.00", "0.00", "0.00", "0.00%"),
    ("2032 – 2036", "2.29", "0.00", "2.29", "0.55%"),
    ("2037 – 2041", "22.34", "0.00", "22.34", "5.42%"),
    ("2042 – 2046", "24.51", "0.00", "24.51", "5.94%"),
    ("2047 – 2055", "40.47", "0.00", "40.47", "9.81%"),
    ("2056 – 2070", "15.61", "51.59", "67.20", "16.29%"),
    ("2071 – 2126", "0.00", "255.63", "255.63", "61.98%"),
    ("Total (2026–2126)", "105.22", "307.22", "412.44", "100.00%"),
  ),
  titulo: "Resumen de jubilaciones esperadas con derecho a pensión por periodo",
  fuente: "Proyección demográfica del modelo actuarial de OLS (detalle anual en Anexo II).",
  anchos: (1.2fr, 1.2fr, 1.1fr, 1.0fr, 0.9fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (7,),
  tamano: 8.5pt,
) <tab_jubilaciones>

#grafico(
  "imagenes/07_resultados/jubilaciones_anuales.png",
  titulo: "Jubilaciones esperadas por año calendario (2026–2126)",
  alt: "Serie anual de jubilaciones esperadas totales, generación actual y reemplazos",
  fuente: "Elaboración propia con base en las proyecciones de retiro de OLS.",
  ancho: 92%,
) <fig_jubilaciones_anuales>

#grafico(
  "imagenes/07_resultados/jubilaciones_por_periodo.png",
  titulo: "Jubilaciones esperadas acumuladas por periodo (G1 vs. Reemplazos G2)",
  alt: "Barras apiladas por periodo de jubilaciones esperadas de generación actual y reemplazos",
  fuente: "Elaboración propia con base en las proyecciones de retiro de OLS.",
  ancho: 88%,
) <fig_jubilaciones_periodo>

== Activos, pasivos y balance actuarial

=== Comportamiento previo de los flujos nominales esperados

Consolidando los flujos monetarios anuales bajo la tasa vigente del `20.00%` (@tab_flujos), durante los primeros veinte años (`2027–2046`) el fondo registra excedentes operativos porque las bajas jubilaciones iniciales permiten que las cuotas superen a los beneficios pagados#ref_nota(4).

Sin embargo, el crecimiento acumulado de pensionados tras los retiros de `2037–2047` provoca que en *2048* ocurra por primera vez un *flujo neto operativo negativo anual #box[(-\$0.62M)]*, al superar los beneficios (`$35.28M`) a las aportaciones (`$34.67M`). A partir de ese punto de inflexión (@fig_flujos_cruce), el desbalance operativo se profundiza de manera acelerada hasta acumular un saldo neto nominal negativo de `-$10,341.40M` al término de los 100 años.

#tabla(
  encabezados: ("Periodo", "Masa salarial", "Aportaciones (20%)", "Pensiones", "Primas antigüedad", "Beneficios totales", "Flujo neto"),
  filas: (
    ("2027 – 2031", "455.30", "91.06", "14.86", "19.96", "34.82", "56.24"),
    ("2032 – 2036", "537.38", "107.48", "7.79", "30.95", "38.74", "68.73"),
    ("2037 – 2041", "636.44", "127.29", "16.55", "39.07", "55.63", "71.66"),
    ("2042 – 2046", "756.38", "151.28", "65.90", "44.45", "110.35", "40.93"),
    ("2047 – 2051", "898.05", "179.61", "135.75", "50.57", "186.33", "-6.72"),
    ("2052 – 2056", "1,066.04", "213.21", "206.64", "60.82", "267.47", "-54.26"),
    ("2057 – 2061", "1,264.59", "252.92", "282.55", "72.80", "355.35", "-102.43"),
    ("2062 – 2126", "66,885.16", "13,377.03", "20,045.43", "3,747.16", "23,792.60", "-10,415.56"),
    ("Total (2027–2126)", "72,499.34", "14,499.87", "20,775.47", "4,065.80", "24,841.27", "-10,341.40"),
  ),
  titulo: "Flujos nominales esperados por periodo bajo el esquema vigente (millones de MXN)",
  fuente: "Consolidado anual de flujos nominales proyectados del plan de OLS.",
  anchos: (1.25fr, 0.95fr, 1.0fr, 0.9fr, 0.95fr, 1.0fr, 0.95fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_alerta: (4,),
  filas_total: (8,),
  tamano: 8.0pt,
  espaciado: (x: 5pt, y: 3.8pt),
) <tab_flujos>

#grafico(
  "imagenes/07_resultados/flujos_aportaciones_vs_beneficios.png",
  titulo: "Aportaciones vigentes (20%) vs. beneficios esperados — Cruce operativo (2027–2070)",
  alt: "Cruce operativo entre aportaciones del 20 por ciento y beneficios esperados en 2048",
  fuente: "Elaboración propia con base en los flujos nominales proyectados de OLS.",
  ancho: 92%,
) <fig_flujos_cruce>

=== Determinación del GAP y Balance Actuarial (Anexo I)

Al descontar todos los flujos proyectados con la tasa de interés técnico del `4.00%` anual (@tab_gap), el valor presente total de las obligaciones futuras del plan asciende a *\$1,752.17M MXN* frente a una masa salarial descontada de *\$6,434.94M MXN*#ref_nota(6). Descontando la reserva ya constituida (`$10.50M`), la *Prima Media General (`GAP`) requerida es de `27.07%`* (`+7.07 pp` por encima del `20.00%` actual).

Resalta la brecha entre generaciones: la plantilla vigente (`G1`) demandaría por sí sola una prima promedio (`AP1`) de `63.45%` debido a que ya acumula edad y antigüedad sin reservas suficientes constituidas en el pasado; en cambio, las cohortes futuras de reemplazo (`G2`) se financiarían prácticamente con una prima (`AP2`) de `21.52%`.

#tabla(
  encabezados: ("Concepto", "Importe (MXN) / Tasa"),
  filas: (
    ("VP Salarios Esperados (Generación Actual G1)", "$876,077,320.27"),
    ("VP Salarios Esperados (Reemplazos G2)", "$5,558,866,069.17"),
    ("Suma Total VP Salarios (Base para cálculo de GAP)", "$6,434,943,389.45"),
    ("VP Beneficios Totales (Generación Actual G1)", "$555,877,500.70"),
    ("VP Beneficios Totales (Reemplazos G2)", "$1,196,292,817.16"),
    ("Suma Total VP Beneficios (Obligaciones brutas)", "$1,752,170,317.86"),
    ("Reserva Inicial Constituida", "$10,500,000.00"),
    ("GAP — Prima Nivelada Requerida", "27.07%"),
    ("AP1 — Prima Promedio Generación Actual", "63.45%"),
    ("AP2 — Prima Promedio Nuevas Generaciones", "21.52%"),
  ),
  titulo: "Determinación de la Prima Media General (GAP) y primas generacionales AP1 / AP2",
  fuente: "Cálculo actuarial a valor presente con tasa técnica del 4.00%.",
  anchos: (2.8fr, 1.4fr),
  alineacion: (x, y) => if x == 1 { right } else { left },
  filas_total: (7,),
  tamano: 8.5pt,
) <tab_gap>

Al comparar activos y pasivos actuariales bajo el régimen contributivo vigente del `20.00%` (@tab_balance_anexo1), se confirma un *déficit actuarial de #box[-\$454,681,639.97] MXN* (equivalente al `25.95%` del pasivo total y a una cobertura de apenas `74.05%`)#ref_nota(6).

#tabla(
  encabezados: ("Concepto (Balance Actuarial Anexo I al 31/12/2026)", "Importe (MXN)"),
  filas: (
    ("Reserva constituida al 31/12/2026", "$10,500,000.00"),
    ("VP aportaciones futuras activos — a) Generación actual (20%)", "$175,215,464.05"),
    ("VP aportaciones futuras activos — b) Nuevas generaciones (20%)", "$1,111,773,213.83"),
    ("VP aportaciones futuras pensionados — a) En curso de pago", "$0.00"),
    ("VP aportaciones futuras pensionados — b) Generación actual", "$0.00"),
    ("VP aportaciones futuras pensionados — c) Nuevas generaciones", "$0.00"),
    ("Total Activo Actuarial", "$1,297,488,677.89"),
    ("VP obligaciones — a) Personal actualmente pensionado", "$20,631,196.17"),
    ("VP obligaciones — b) Personal actualmente activo (G1)", "$535,246,304.53"),
    ("VP obligaciones — c) Personal nuevas generaciones (G2)", "$1,196,292,817.16"),
    ("Total Pasivo Actuarial", "$1,752,170,317.86"),
    ("(Déficit) / Superávit Actuarial", "-$454,681,639.97"),
  ),
  titulo: "Balance Actuarial al 31 de diciembre de 2026 (Formato Anexo I — Grupo Abierto)",
  fuente: "Balance Actuarial al 31 de diciembre de 2026 de OLS.",
  anchos: (2.6fr, 1.3fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_total: (6, 10),
  filas_alerta: (11,),
  tamano: 8.5pt,
  espaciado: (x: 8pt, y: 5.5pt),
) <tab_balance_anexo1>

== Años de suficiencia del plan

La proyección anual de la reserva matemática manteniendo sin cambios las cuotas vigentes (`20.00%`) confirma la insuficiencia estructural de largo plazo#ref_nota(7):

#indicadores(
  indicador("Reserva máxima (2059)", "$506.20M", detalle: "Pico alcanzado en el año 33 de proyección"),
  indicador("Último saldo positivo (2074)", "$53.92M", detalle: "48 años completos de suficiencia operativa"),
)

#indicadores(
  indicador("Año de agotamiento", "2075", detalle: "Primer saldo negativo (-$10.57M) en el año 49", destacado: true),
  indicador("Déficit al cierre (2126)", "-$22,963.67M", detalle: "Pasivo acumulado no fondeado al año 100", destacado: true),
)

El fondo vigente atraviesa tres fases (@tab_reserva_orig_hitos y @fig_reserva_original): acumulación hasta alcanzar `$506.20M` en `2059`, descapitalización acelerada entre `2060` y `2074`, y *agotamiento definitivo en 2075* (saldo #box[`-$10.57M`]), derivando en un déficit creciente que alcanza #box[`-$22,963.67M`] hacia `2126`. En términos de auditoría, *el plan solo es solvente durante 48 años completos (`2026–2074`)*.

#tabla(
  encabezados: ("Año", "Año proj.", "Nómina esperada", "Aport. (20%)", "Beneficios ($)", "Interés año", "Reserva matemática", "Estatus fondo"),
  filas: (
    ("2026", "0", "$0.00", "$0.00", "$0.00", "$0.00", "$10.50M", "Saldo inicial"),
    ("2031", "5", "$97.07M", "$19.41M", "$8.63M", "$2.41M", "$73.52M", "Acumulación"),
    ("2036", "10", "$114.77M", "$22.95M", "$9.36M", "$5.77M", "$163.62M", "1as jubilaciones G1"),
    ("2041", "15", "$136.20M", "$27.24M", "$15.63M", "$10.20M", "$276.90M", "Acumulación"),
    ("2046", "20", "$161.78M", "$32.36M", "$28.89M", "$14.56M", "$381.95M", "Acumulación"),
    ("2048", "22", "$173.35M", "$34.67M", "$35.28M", "$16.05M", "$416.57M", "1er flujo neto < 0"),
    ("2059", "33", "$252.55M", "$50.51M", "$69.22M", "$20.19M", "$506.20M", "Reserva máxima"),
    ("2074", "48", "$423.22M", "$84.64M", "$148.49M", "$4.53M", "$53.92M", "Último año solvente"),
    ("2075", "49", "$438.06M", "$87.61M", "$154.27M", "$2.16M", "-$10.57M", "Agotamiento"),
    ("2099", "73", "$1,000.39M", "$200.08M", "$357.62M", "-$147.60M", "-$3,995.19M", "Déficit creciente"),
    ("2126", "100", "$2,532.45M", "$506.49M", "$903.97M", "-$867.93M", "-$22,963.67M", "Cierre deficitario"),
  ),
  titulo: "Hitos de evolución de la reserva matemática — Modelo Original (20.00%, millones de MXN)",
  fuente: "Proyección financiera anual del esquema vigente (20.00%).",
  anchos: (0.6fr, 0.55fr, 1.0fr, 0.85fr, 0.95fr, 0.85fr, 1.1fr, 1.25fr),
  alineacion: (x, y) => if x in (0, 1, 7) { left } else { right },
  filas_total: (6,),
  filas_alerta: (8, 10),
  tamano: 8.1pt,
  espaciado: (x: 5pt, y: 5pt),
) <tab_reserva_orig_hitos>

#grafico(
  "imagenes/07_resultados/reserva_modelo_original.png",
  titulo: "Evolución de la reserva matemática bajo condiciones vigentes (20.00%)",
  alt: "Curva de evolución de reserva bajo el modelo vigente del 20 por ciento mostrando agotamiento en 2075",
  fuente: "Elaboración propia con base en la proyección del esquema vigente de OLS.",
  ancho: 92%,
) <fig_reserva_original>

// ============================================================================
// 8. ALTERNATIVAS DE FINANCIAMIENTO SOSTENIBLE
// ============================================================================
= Alternativas de financiamiento sostenible

Para subsanar el déficit actuarial (`-$454.68M MXN`) y asegurar la solvencia íntegra del fondo durante todo el horizonte centenario, se estructuraron dos propuestas de financiamiento completo#ref_nota(8).

== Propuesta 1: Prima Media General (GAP) y tres variantes de reparto

La Propuesta 1 incrementa de inmediato y de manera uniforme la aportación conjunta de `20.00%` a *`27.07%`* (`+7.07 pp`). Bajo cualquiera de las tres formas de repartir esa cuota entre OLS y los colaboradores (@tab_gap_variantes y @fig_gap_tasas), el fondo recibe el mismo flujo total anual, acumula una reserva máxima de `$2,183.80M` en `2099` y cierra exactamente en `$0.00` en `2126` (@fig_gap_tres_reservas):

- *Variante 1A (Empresa fija `8.00%` / Trabajador asume excedente `19.07%`):* protege totalmente el presupuesto patronal ante la fusión, trasladando un aumento de `+7.07 pp` al colaborador (`12.00%` actual a `19.07%`).
- *Variante 1B (Reparto equitativo `50% / 50%`):* divide el esfuerzo en partes iguales (`13.53%` empresa y `13.53%` trabajador), suavizando el ajuste para el empleado (`+1.53 pp`) a cambio de elevar la contribución de OLS (`+5.53 pp`).
- *Variante 1C (`1/3` Empresa / `2/3` Trabajador):* asigna `9.02%` al patrón (`+1.02 pp`) y `18.04%` al trabajador (`+6.04 pp`) como solución intermedia negociada.

#tabla(
  encabezados: ("Variante de reparto GAP", "% Empresa", "% Trabajador", "% Total GAP", "Reserva máxima (2099)", "Reserva cierre 2126"),
  filas: (
    ("Variante 1A: Empresa fija 8% / Trabajador excedente", "8.00%", "19.07%", "27.07%", "$2,183,798,556.99", "$0.00"),
    ("Variante 1B: Reparto equitativo (50% / 50%)", "13.53%", "13.53%", "27.07%", "$2,183,798,556.99", "$0.00"),
    ("Variante 1C: Reparto 1/3 Empresa y 2/3 Trabajador", "9.02%", "18.04%", "27.07%", "$2,183,798,556.99", "$0.00"),
  ),
  titulo: "Resumen de las tres variantes de aportación bajo Prima Media General (GAP)",
  fuente: "Proyección financiera bajo método GAP nivelado de OLS. Nota: Las sumas de porcentajes individuales pueden diferir en ±0.01 pp respecto al total GAP (27.0658%) por redondeo a dos decimales.",
  anchos: (2.3fr, 0.75fr, 0.85fr, 0.85fr, 1.35fr, 1.0fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  tamano: 8.3pt,
) <tab_gap_variantes>

#grafico(
  "imagenes/08_alternativas/gap_distribucion_tasas.png",
  titulo: "Distribución de tasas de aportación entre empresa y trabajador — 3 variantes GAP",
  alt: "Barras apiladas comparando la tasa de empresa y trabajador en las variantes 1A, 1B y 1C",
  fuente: "Elaboración propia con base en las tres variantes de reparto GAP.",
  ancho: 86%,
) <fig_gap_tasas>

Para confirmar visualmente la equivalencia financiera y la extinción exacta en `$0.00` al cierre de `2126`, la @fig_gap_tres_reservas presenta la curva individual de cada variante.

#figure(
  block(breakable: false)[
    #block(width: 100%, radius: 12pt, clip: true, stroke: 0.6pt + color_borde, inset: 8pt)[
      #grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 6pt,
        image("imagenes/08_alternativas/reserva_gap_1a.png", width: 100%, alt: "Reserva Variante 1A"),
        image("imagenes/08_alternativas/reserva_gap_1b.png", width: 100%, alt: "Reserva Variante 1B"),
        image("imagenes/08_alternativas/reserva_gap_1c.png", width: 100%, alt: "Reserva Variante 1C"),
      )
    ]
    #block(width: 100%, above: 0.7em, below: 0pt)[
      #set align(left)
      #text(size: 8pt, fill: color_medio)[Fuente: Elaboración propia con base en la proyección de reservas bajo Prima Media General.]
    ]
  ],
  caption: [Evolución individual de la reserva matemática — Variantes 1A, 1B y 1C (MXN)],
  kind: image,
  supplement: [Figura],
) <fig_gap_tres_reservas>

== Propuesta 2: GAP Escalonado en cuatro periodos de control

Para evitar aumentos abruptos en las retenciones salariales de corto plazo, la Propuesta 2 mantiene fija la cuota patronal en *`8.00%`* y distribuye la tasa total en *cuatro periodos de control*, aumentando la prima en `+15.00%` en cada transición (@tab_gap_esc_calc y @tab_gap_esc_periodos)#ref_nota(8).

Durante los primeros nueve años de aportación efectiva (`2027–2035`, periodo de control `2026–2035`, ya que en el punto focal `t = 0` no se devengan salarios ni aportaciones), la tasa conjunta inicia en *`19.68%`*, por lo que la cuota del trabajador (`11.68%`) comienza incluso `0.32 pp` por debajo de la aportación vigente (`12.00%`). Conforme avanza el calendario hacia `2036`, `2046` y `2066`, la tasa conjunta sube a `22.63%`, `26.02%` y `29.93%` (@fig_tasas_escalonada). Al diferir una parte del fondeo hacia años futuros de mayor nómina nominal, la reserva acumula un pico `33.10%` menor (`$1,461.00M` en `2099`) y cierra igualmente en `$0.00` en `2126` (@fig_reserva_escalonada).

#tabla(
  encabezados: ("Parámetro del GAP Escalonado", "Importe / Resultado"),
  filas: (
    ("Suma de Salarios Ponderados en Valor Presente", "$8,851,171,217.18"),
    ("Valor Presente Anual de Beneficios Totales", "$1,752,170,317.86"),
    ("Reserva Inicial Constituida", "$10,500,000.00"),
    ("GAP Base Escalonado (Periodo 1)", "19.68%"),
    ("Reserva Máxima Alcanzada (2099)", "$1,460,995,035.72"),
    ("Reserva al Cierre 2126 (Año 100)", "$0.00"),
  ),
  titulo: "Cálculo del GAP Base Escalonado y métricas de suficiencia",
  fuente: "Modelo financiero de GAP Escalonado a cuatro periodos de control.",
  anchos: (2.6fr, 1.5fr),
  alineacion: (x, y) => if x == 1 { right } else { left },
  filas_total: (3,),
  tamano: 8.5pt,
) <tab_gap_esc_calc>

#tabla(
  encabezados: ("Periodo", "Años proyección", "Años calendario", "Factor etapa", "GAP Escalonado", "% Empresa", "% Trabajador"),
  filas: (
    ("1", "0 – 9", "2026 – 2035", "1.0000", "19.68%", "8.00%", "11.68%"),
    ("2", "10 – 19", "2036 – 2045", "1.1500", "22.63%", "8.00%", "14.63%"),
    ("3", "20 – 39", "2046 – 2065", "1.3225", "26.02%", "8.00%", "18.02%"),
    ("4", "40 – 100", "2066 – 2126", "1.5209", "29.93%", "8.00%", "21.93%"),
  ),
  titulo: "Estructura de tasas por periodo de control — GAP Escalonado (+15% por etapa)",
  fuente: "Estructura progresiva de aportaciones de la Propuesta 2. Nota: En el Periodo 1 (t = 0–9), el año focal 2026 (t = 0) no devenga salarios, por lo que la tasa inicial opera durante 9 años efectivos de aportación (2027–2035).",
  anchos: (0.6fr, 0.85fr, 1.1fr, 0.85fr, 1.0fr, 0.85fr, 0.95fr),
  alineacion: (x, y) => if x <= 2 { left } else { right },
  tamano: 8.4pt,
) <tab_gap_esc_periodos>

#grafico(
  "imagenes/08_alternativas/reserva_prima_escalonada.png",
  titulo: "Evolución de la reserva matemática — Propuesta 2 (GAP Escalonado)",
  alt: "Curva de evolución de reserva matemática bajo GAP escalonado en 4 periodos de control",
  fuente: "Elaboración propia con base en la proyección de reserva de Propuesta 2.",
  ancho: 92%,
) <fig_reserva_escalonada>

#grafico(
  "imagenes/08_alternativas/tasas_prima_escalonada.png",
  titulo: "Tasas de aportación por periodo de control — GAP Escalonado vs. tasa vigente",
  alt: "Barras apiladas de tasas empresa y trabajador en los cuatro periodos del GAP escalonado",
  fuente: "Elaboración propia con base en la escala de cuotas de Propuesta 2.",
  ancho: 88%,
) <fig_tasas_escalonada>

== Comparación integral de esquemas de financiamiento

Contrastando los cinco esquemas resumidos en la @tab_comparacion_esquemas y la @fig_comp_trayectorias, destacan tres criterios clave para la toma de decisiones previa a la fusión:

1. *Suficiencia financiera:* continuar con el `20.00%` vigente resulta inviable por su déficit presente (`-$454.68M`) y su quiebra proyectada en `2075`. Tanto el `GAP` nivelado (`1A–1C`) como el `GAP Escalonado` (`Propuesta 2`) garantizan suficiencia íntegra en `2126`.
2. *Gradualidad y clima laboral:* las variantes `1A` y `1C` elevan bruscamente el descuento al salario actual (`+7.07 pp` y `+6.04 pp`), lo que podría generar resistencia sindical. En cambio, *Propuesta 2 (`GAP Escalonado`)* permite una transición gradual sin impacto negativo durante los primeros nueve años de aportación efectiva (`2027–2035`, con `11.68%` laboral), mientras que la *Variante 1B (`50/50`)* ofrece el balance equitativo más sólido si OLS acepta aportar `13.53%`.
3. *Eficiencia de capital acumulado:* el *GAP Escalonado* requiere inmovilizar hasta `$722.80M` menos de reserva máxima (`$1,461.00M` frente a `$2,183.80M`) manteniendo fija la cuota de la empresa en `8.00%`, reduciendo riesgos financieros de administración mientras se consolida la fusión.

// ============================================================================
// 9. ANÁLISIS DE SENSIBILIDAD Y GESTIÓN DE RIESGOS
// ============================================================================
= Análisis de sensibilidad y gestión de riesgos

Como buena práctica actuarial para transacciones corporativas, se midió qué ocurre con el diagnóstico del plan si cambian las condiciones financieras de mercado o los comportamientos demográficos esperados.

== Sensibilidad cuantitativa a la tasa técnica de descuento

Manteniendo constantes los flujos nominales proyectados de sueldos y beneficios para aislar exclusivamente el efecto financiero del rendimiento del fondo (@tab_sensibilidad_tasa y @fig_sensibilidad), se evaluó una variación de *`±0.50` puntos porcentuales (`±50 pb`, puntos base)* respecto a la tasa base del `4.00%` (recuérdese que `100 pb = 1.00 pp`, por lo que `50 pb` equivalen exactamente a `0.50` puntos porcentuales):

#tabla(
  encabezados: ("Escenario de tasa técnica", "VP Beneficios totales", "Déficit Anexo I (20%)", "GAP requerido", "Agotamiento vigente"),
  filas: (
    ("Conservador (3.50%, -50 pb)", "$2,316.29M", "-$680.31M", "28.37%", "2073 (46 años)"),
    ("Base del estudio (4.00%)", "$1,752.17M", "-$454.68M", "27.07%", "2075 (48 años)"),
    ("Optimista (4.50%, +50 pb)", "$1,346.73M", "-$296.56M", "25.70%", "2078 (51 años)"),
  ),
  titulo: "Análisis de sensibilidad cuantitativa ante cambios en la tasa técnica (±50 puntos base)",
  fuente: "Cálculo actuarial de sensibilidad sobre los flujos nominales proyectados.",
  anchos: (1.5fr, 1.1fr, 1.1fr, 0.9fr, 1.1fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_alerta: (0,),
  filas_total: (1,),
  tamano: 8.3pt,
) <tab_sensibilidad_tasa>

#grafico(
  "imagenes/09_sensibilidad/sensibilidad_tasa_tecnica.png",
  titulo: "Impacto de la tasa técnica (±50 pb) sobre el GAP requerido y el déficit actuarial",
  alt: "Gráfica dual comparando el impacto de tasas técnicas de 3.5, 4.0 y 4.5 por ciento en GAP y déficit",
  fuente: "Elaboración propia con base en el análisis de sensibilidad financiera.",
  ancho: 94%,
) <fig_sensibilidad>

Si el rendimiento esperado del fideicomiso cae `50 puntos base` (de `4.00%` a `3.50%`, igualando el ritmo de crecimiento salarial), el déficit actuarial aumenta en `+49.62%` (hasta `-$680.31M`) y el fondo se agota dos años antes (`2073`). Por el contrario, aun en un escenario optimista del `4.50%`, la cuota vigente del `20.00%` *continúa siendo insuficiente* y colapsa en `2078`.

=== Sensibilidad cuantitativa a los factores de rotación por categoría laboral

Para transparentar ante el equipo auditor el impacto real del ajuste demográfico propio (`1.25 / 0.75 / 0.40` sobre la rotación voluntaria de `demograficos.csv`), se corrió un escenario de contraste en `proyecto.ipynb` empleando la *tabla base original sin ponderación* (`f_c = 1.00` en Analistas, Gerentes y Directores) bajo idénticas hipótesis financieras (`i = 4.00%`, `g = 3.50%`, `b = 2.50%`, base anual al cierre).

#tabla(
  encabezados: ("Escenario de rotación", "Jubilaciones (100 años)", "VP Beneficios", "Déficit Anexo I (20%)", "GAP requerido", "Agotamiento vigente"),
  filas: (
    ("Tabla base sin ajuste (1.00x / 1.00x / 1.00x)", "456.82", "$1,889.06M", "-$600.06M", "29.39%", "2071 (44 años)"),
    ("Escenario adoptado (1.25x / 0.75x / 0.40x)", "412.44", "$1,752.17M", "-$454.68M", "27.07%", "2075 (48 años)"),
    ("Efecto neto del ajuste adoptado", "-44.38", "-$136.89M", "+$145.38M", "-2.32 pp", "+4 años"),
  ),
  titulo: "Sensibilidad cuantitativa a los factores de ponderación de rotación voluntaria",
  fuente: "Corrida de contraste ejecutada en proyecto.ipynb (Sección 6) bajo tasa técnica del 4.00%.",
  anchos: (1.8fr, 0.9fr, 0.9fr, 1.05fr, 0.85fr, 1.05fr),
  alineacion: (x, y) => if x == 0 { left } else { right },
  filas_alerta: (0,),
  filas_total: (1,),
  tamano: 8.1pt,
  espaciado: (x: 5pt, y: 5pt),
) <tab_sensibilidad_rotacion>

Como muestra la @tab_sensibilidad_rotacion, el peso dominante de los `280` Analistas (`85.63%` de la plantilla) implica que incrementar su rotación en `+25%` reduce las jubilaciones esperadas en `44.38` personas, disminuyendo el `GAP` requerido en `2.32 pp` (de `29.39%` a `27.07%`) y el déficit actuarial en `$145.38M` frente a la tabla neutra (`1.00x`). Crucialmente, el diagnóstico estructural no cambia: sin ajuste de rotación, el plan vigente al `20.00%` sería aún más deficitario (`-$600.06M`) y se agotaría cuatro años antes (`2071`), lo que subraya la importancia de monitorear la rotación operativa real tras la fusión.

== Matriz cualitativa de sensibilidad financiera y demográfica

La @tab_matriz_riesgos sintetiza los cinco factores financieros y demográficos que requieren vigilancia anual tras la fusión.

#tabla(
  encabezados: ("Variable de riesgo", "Supuesto base", "Desviación adversa", "Mecanismo de impacto en el costo del plan"),
  filas: (
    ("Tasa técnica de descuento", "4.00% anual", "Menor rendimiento financiero", "Eleva el valor presente de obligaciones de largo plazo y frena el crecimiento de la reserva"),
    ("Crecimiento salarial", "3.50% anual", "Aumentos salariales superiores", "Incrementa el promedio de los últimos 60 salarios y el monto de las primas quinquenales"),
    ("Incremento de pensiones", "2.50% anual", "Mayor actualización inflacionaria", "Encarece las rentas vitalicias ya otorgadas a lo largo de todo el retiro"),
    ("Rotación voluntaria por puesto", "1.25 / 0.75 / 0.40", "Menor rotación en Analistas", "Más trabajadores cumplen 15 años de antigüedad y adquieren derecho a pensión"),
    ("Longevidad en retiro", "Tabla estándar H/M", "Mayor esperanza de vida", "Extiende los años de pago más allá de los 85–90 años, elevando el costo total"),
  ),
  titulo: "Matriz de riesgos y sensibilidad estructural sobre hipótesis clave",
  fuente: "Evaluación cualitativa de riesgos actuariales sobre hipótesis de OLS.",
  anchos: (1.2fr, 0.9fr, 1.1fr, 2.2fr),
  alineacion: left,
  tamano: 8.2pt,
  espaciado: (x: 6pt, y: 5pt),
) <tab_matriz_riesgos>

// ============================================================================
// 10. OPCIONES PARA MEJORAR EL PROGRAMA DE BENEFICIOS Y HOJA DE RUTA
// ============================================================================
= Opciones para mejorar el programa de beneficios y hoja de ruta de implementación

Más allá de elegir un esquema de financiamiento equilibrado, se presentan opciones estratégicas para modernizar la compensación tanto en beneficio de los colaboradores como de OLS, en cumplimiento con el entorno regulatorio y fiscal mexicano.

== Contexto regulatorio y fiscal en México (IMSS 2030 y Previsión Social)

1. *Presión por reforma IMSS al 2030:* conforme a la *Ley del Seguro Social* @lss_mexico, la cuota patronal en Cesantía en Edad Avanzada y Vejez sube gradualmente desde `3.15%` hasta *`11.875%`* del *Salario Base de Cotización (`SBC`)* (salario integrado sobre el que cotiza el trabajador ante el seguro social), llevando la carga total del ramo hacia `15%` en `2030`. Si OLS no coordina su plan privado con esta pensión legal, enfrentará un *"doble costo"* al asumir incrementos crecientes ante el IMSS mientras mantiene un esquema complementario sin integración.
2. *Eficiencia tributaria de la Previsión Social:* de acuerdo con la *Ley del Impuesto sobre la Renta (`LISR`)* @lisr_mexico, otorgar mejoras exclusivamente en sueldo nominal genera *Impuesto sobre la Renta (`ISR`)* e integra al `SBC`. Canalizar parte de los ajustes hacia prestaciones de previsión social exentas (cuidando el tope del `40%` de la *Unidad de Medida y Actualización —`UMA`— diaria* en conceptos como vales de despensa) mejora el ingreso neto disponible del empleado sin encarecer las cuotas de seguridad social.
3. *Cumplimiento laboral obligatorio:* toda actualización al paquete de prestaciones debe articularse con los programas vigentes de prevención de riesgos psicosociales (*`NOM-035`*, Norma Oficial Mexicana aplicable a todos los centros de trabajo) y, en su caso, de teletrabajo (*`NOM-037`*, obligatoria cuando personal administrativo labore más del `40%` de su jornada de forma remota).

== Alternativas de optimización diferenciadas por perfil

Dada la composición de la plantilla (`280` Analistas vs. `47` Gerentes y Directores), se proponen mejoras diferenciadas (@tab_opciones_mejora):

- *Opciones enfocadas en los trabajadores:*
  - *Esquema de Beneficios Flexibles por presupuesto:* permite a cada empleado asignar una bolsa de puntos entre salud, apoyo familiar, desarrollo y tiempo libre sin incrementar el gasto patronal.
  - *Perfil operativo (`Analistas`, `85.63%`):* privilegiar liquidez y ahorro fiscalmente eficiente (Fondo de Ahorro con aportación paritaria, vales de despensa y bonos ligados a permanencia) para contener la alta rotación operativa.
  - *Perfil ejecutivo (`Gerentes` y `Directores`, `14.37%`):* reforzar protección patrimonial y retención a largo plazo mediante *Seguro de Gastos Médicos Mayores (`SGMM`)*, seguro de vida y portabilidad de ahorro complementario.
- *Opciones enfocadas en Operadora Logística del Sureste (empresa):*
  - *Migración hacia GAP Escalonado (`Propuesta 2`) o Reparto `1B`/`1C`:* blinda la aportación de la empresa en `8.00%` o acuerda un esquema compartido previo al cierre de la fusión.
  - *Integración de la pensión privada con el IMSS:* ajustar la meta de retiro para complementar un objetivo conjunto de tasa de reemplazo (por ejemplo, `70%–80%` sumando IMSS y plan OLS) en lugar de garantizar el `100%` adicional, eliminando duplicidades hacia `2030`.
  - *Transición de nuevos ingresos hacia Contribución Definida (`CD`):* respetar íntegros los derechos adquiridos de la plantilla actual (`G1`) bajo el modelo saneado, y migrar gradualmente a las futuras contrataciones (`G2`) hacia cuentas individuales de *Contribución Definida* (donde la empresa solo compromete una aportación conocida sin absorber riesgos futuros de longevidad ni tasas).

#tabla(
  encabezados: ("Iniciativa de mejora", "Beneficio para el trabajador", "Impacto financiero y estratégico en OLS"),
  filas: (
    ("Adoptar GAP Escalonado (P1–P4)", "Cuota laboral inicia en 11.68% (< 12% actual) durante 9 años efectivos (2027–2035)", "Mantiene cuota OLS en 8.00% y cierra déficit en $0.00"),
    ("Beneficios Flexibles + Fondo Ahorro", "Mayor ingreso neto disponible libre de ISR", "Mejora retención operativa de Analistas a costo neutro"),
    ("Paquete SGMM + Retiro (Ger./Dir.)", "Cobertura médica familiar de alto valor percibido", "Retiene talento directivo clave durante la fusión"),
    ("Integración con pensión IMSS 2030", "Claridad en meta conjunta de jubilación", "Evita doble costo frente al alza legal del SBC al 15%"),
    ("Cuentas CD para nuevas cohortes (G2)", "Saldo individual portable desde el primer día", "Transfiere riesgo demográfico futuro y fondea G2 al costo"),
  ),
  titulo: "Comparación estratégica de opciones de mejora para trabajadores y empresa",
  fuente: "Recomendaciones estratégicas diseñadas para el comité directivo de OLS.",
  anchos: (1.4fr, 1.5fr, 1.7fr),
  alineacion: left,
  tamano: 8.2pt,
  espaciado: (x: 6pt, y: 5.5pt),
) <tab_opciones_mejora>

== Hoja de ruta de implementación, comunicación y gobierno

Una vez aprobada la reforma de financiamiento antes del cierre de la fusión, la ejecución ordenada requiere formalizar el plan mediante un fideicomiso irrevocable ante la *Secretaría de Hacienda y Crédito Público (`SHCP`)*, el *Servicio de Administración Tributaria (`SAT`)* y la *Comisión Nacional del Sistema de Ahorro para el Retiro (`CONSAR`)*, respetando las reglas de inversión de la *Comisión Nacional Bancaria y de Valores (`CNBV`)* para deducibilidad fiscal (@tab_hoja_ruta).

#tabla(
  encabezados: ("Etapa", "Actividad crítica / entregable", "Requisito normativo y de control"),
  filas: (
    ("Implementación jurídica", "Redacción del Reglamento del Plan y reglas operativas", "Definir elegibilidad, derechos adquiridos, fórmula y gobierno"),
    ("Vehículo fiscal", "Constitución de Fideicomiso Irrevocable y Comité Técnico", "Regla de inversión LISR: 30% valores federales / 70% autorizados CNBV"),
    ("Registros oficiales", "Inscripción y avisos ante autoridades", "Registro formal ante SHCP/SAT y CONSAR para deducibilidad"),
    ("Comunicación interna", "Campaña multicanal y simuladores por perfil", "Visibilizar paquete total y explicar transición gradual de cuotas"),
    ("Administración anual", "Valuación actuarial anual NIF D-3 y monitoreo", "Recalcular OBD/CLSA, auditar rotación real y rebalancear reservas"),
  ),
  titulo: "Hoja de ruta operativa, regulatoria y de gobierno del plan",
  fuente: "Plan de implementación alineado a la normativa laboral y fiscal mexicana.",
  anchos: (1.1fr, 1.7fr, 2.0fr),
  alineacion: left,
  tamano: 8.2pt,
  espaciado: (x: 6pt, y: 4.5pt),
) <tab_hoja_ruta>

// ============================================================================
// 11. COMENTARIOS GENERALES, LIMITACIONES Y DICTAMEN PROFESIONAL
// ============================================================================
= Comentarios generales, limitaciones y dictamen profesional

== Hallazgos estratégicos y recomendaciones para la fusión

1. *Contingencia material si se mantiene el régimen vigente (`20.00%`):* la auditoría financiera debe registrar que la reserva constituida (`$10.50M`) y las aportaciones actuales no sostienen el plan. Existe un déficit actuarial presente de *-\$454.68M MXN* y un agotamiento del fondo en *2075*, comprometiendo la viabilidad financiera posterior a la fusión.
2. *Recomendación preferente de saneamiento:* para viabilizar la operación sin reducir el ingreso disponible de la plantilla operativa ni elevar el gasto patronal inmediato, se recomienda adoptar la *Propuesta 2 (`GAP Escalonado`, de `19.68%` a `29.93%`)* manteniendo fija la aportación de OLS en `8.00%`; alternativamente, si la entidad fusionante prefiere extinguir el ajuste desde el día uno con reparto simétrico, se recomienda negociar la *Variante 1B (`13.53% / 13.53%`)*.
3. *Control de rotación y doble costo IMSS:* dado que una reducción en la rotación de Analistas o una caída de rendimientos por debajo de `4.00%` ampliaría de inmediato el déficit, conviene complementar la reforma financiera con una transición gradual de futuras generaciones hacia cuentas individuales (`CD`) y la constitución formal del fideicomiso.

== Limitaciones técnicas del estudio

- Los resultados dependen de la integridad de los censos entregados por OLS al corte de octubre de `2026` y del supuesto de mantener constante una plantilla operativa de `327` plazas durante `100` años bajo grupo abierto.
- Las tasas financieras (`4.00%` interés técnico, `3.50%` crecimiento salarial y `2.50%` incremento a pensiones) fueron definidas por la empresa como base contractual; variaciones económicas sostenidas alterarán los requerimientos de fondeo conforme al análisis de sensibilidad.
- Los factores de ajuste a la rotación voluntaria por categoría representan un criterio técnico estimado ante la ausencia de estadística histórica de rotación propia de OLS y deberán calibrarse periódicamente.
- El Balance Actuarial (Anexo I) evalúa solvencia financiera integral a grupo abierto; para fines contables anuales en estados financieros tras la fusión deberá emitirse la cédula cerrada correspondiente a *NIF D-3*.

#pagebreak(weak: true)
== Dictamen actuarial

#nota(
  titulo: "Dictamen profesional — Consultoría EME",
  tipo: "conclusion",
  contenido: [
    Con base en los datos censales actualizados al *31 de diciembre de 2026*, las cláusulas del Contrato Colectivo de Trabajo y la modelación actuarial verificable en `proyecto.ipynb` y `valuacion_actuarial_OLS_final.xlsx`, *Consultoría EME* dictamina que:

    1. *El esquema vigente de aportaciones (`8.00%` empresa + `12.00%` trabajador = `20.00%`) es financieramente INSUFICIENTE a largo plazo.* Bajo las hipótesis base, el plan registra un *déficit actuarial de #box[-\$454,681,639.97] MXN*#ref_nota(6), ofrece únicamente *48 años completos de suficiencia* y agota su reserva matemática en el año *2075*#ref_nota(7).
    2. *El equilibrio actuarial pleno (`$0.00` al cierre de `2126`) es alcanzable mediante dos alternativas validadas:* la *Propuesta 1 (`GAP` nivelado de `27.07%`)* en cualquiera de sus tres variantes de reparto (`1A`, `1B`, `1C`), o la *Propuesta 2 (`GAP Escalonado` en cuatro etapas del `19.68%` al `29.93%`)* con cuota patronal fija en `8.00%`#ref_nota(8).

    Se recomienda a la Dirección General y al comité de auditoría por fusión aprobar la migración hacia una de las dos soluciones autosuficientes antes de concluir la transacción corporativa e instituir valuaciones actuariales anuales de seguimiento bajo `NIF D-3`.
  ],
)

#block(
  width: 100%,
  above: 1.4em,
  below: 0.6em,
  inset: (x: 16pt, y: 14pt),
  radius: 12pt,
  fill: color_blanco,
  stroke: 0.6pt + color_borde,
  breakable: false,
)[
  #set par(justify: false)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 24pt,
    [
      #text(font: fuente-titulos, size: 8pt, weight: "semibold", fill: color_medio)[EMISIÓN Y RESPALDO PROFESIONAL]
      #v(4pt)
      #text(font: fuente-titulos, size: 11pt, weight: "bold", fill: color_navy)[Consultoría EME — Equipo Actuarial]
      #v(2pt)
      #text(size: 8.8pt, fill: color_texto)[
        Licenciatura en Actuaría · Facultad de Matemáticas\
        Universidad Autónoma de Yucatán (UADY)\
        Mérida, Yucatán, México
      ]
    ],
    [
      #text(font: fuente-titulos, size: 8pt, weight: "semibold", fill: color_medio)[VALIDACIÓN DEL DICTAMEN]
      #v(24pt)
      #line(length: 85%, stroke: 0.7pt + color_navy)
      #v(4pt)
      #text(font: fuente-titulos, size: 8.8pt, weight: "semibold", fill: color_navy)[Equipo Consultor — Consultoría EME]\
      #text(size: 8.2pt, fill: color_medio)[Fecha de emisión: #fecha_entrega · Fecha focal: #fecha_valuacion]
    ],
  )
]

// ============================================================================
// 12. ANEXOS TÉCNICOS
// ============================================================================
#anexos[

= Balance Actuarial al 31 de diciembre de 2026 <anexo_i>

Se presenta íntegramente el Balance Actuarial al `31/12/2026` bajo el enfoque de grupo abierto y la tasa de aportación vigente del `20.00%`#ref_nota(6).

#tabla(
  encabezados: ("Rubro del Balance Actuarial (Anexo I)", "Importe al 31/12/2026 (MXN)"),
  filas: (
    ("ACTIVO ACTUARIAL: Reserva constituida al 31/12/2026", "$10,500,000.00"),
    ("VP aportaciones futuras activos — a) Generación actual (20%)", "$175,215,464.05"),
    ("VP aportaciones futuras activos — b) Nuevas generaciones (20%)", "$1,111,773,213.83"),
    ("VP aportaciones futuras pensionados — a) En curso de pago", "$0.00"),
    ("VP aportaciones futuras pensionados — b) Generación actual", "$0.00"),
    ("VP aportaciones futuras pensionados — c) Nuevas generaciones", "$0.00"),
    ("TOTAL ACTIVO ACTUARIAL", "$1,297,488,677.89"),
    ("PASIVO ACTUARIAL: VP obligaciones — a) Personal pensionado", "$20,631,196.17"),
    ("VP obligaciones — b) Personal actualmente activo (G1)", "$535,246,304.53"),
    ("VP obligaciones — c) Personal nuevas generaciones (G2)", "$1,196,292,817.16"),
    ("TOTAL PASIVO ACTUARIAL", "$1,752,170,317.86"),
    ("(DÉFICIT) / SUPERÁVIT ACTUARIAL", "-$454,681,639.97"),
  ),
  titulo: "Transcripción oficial del Balance Actuarial (Anexo I) al 31/12/2026",
  fuente: "Balance Actuarial al 31/12/2026 del modelo actuarial de OLS.",
  anchos: (2.8fr, 1.3fr),
  alineacion: (x, y) => if x == 1 { right } else { left },
  filas_total: (6, 10),
  filas_alerta: (11,),
  tamano: 8.4pt,
) <tab_anexo_i>

= Detalle anual de jubilaciones esperadas (2026–2126) <anexo_ii>

Se incluye la cédula anual completa de los `101` años evaluados (`2026` a `2126`) con el número esperado de jubilaciones con derecho a pensión para la Generación Actual (`G1`), los Reemplazos (`G2`), el total anual y el acumulado histórico#ref_nota(3). El año pico (`2047`, `8.01` jubilaciones esperadas) se destaca en color rosa.

#let filas_anexo_ii = (
    ("2026", "0", "0.00", "0.00", "0.00", "0.00"),
    ("2027", "1", "0.00", "0.00", "0.00", "0.00"),
    ("2028", "2", "0.00", "0.00", "0.00", "0.00"),
    ("2029", "3", "0.00", "0.00", "0.00", "0.00"),
    ("2030", "4", "0.00", "0.00", "0.00", "0.00"),
    ("2031", "5", "0.00", "0.00", "0.00", "0.00"),
    ("2032", "6", "0.00", "0.00", "0.00", "0.00"),
    ("2033", "7", "0.00", "0.00", "0.00", "0.00"),
    ("2034", "8", "0.00", "0.00", "0.00", "0.00"),
    ("2035", "9", "0.00", "0.00", "0.00", "0.00"),
    ("2036", "10", "2.29", "0.00", "2.29", "2.29"),
    ("2037", "11", "1.49", "0.00", "1.49", "3.78"),
    ("2038", "12", "4.45", "0.00", "4.45", "8.23"),
    ("2039", "13", "3.60", "0.00", "3.60", "11.83"),
    ("2040", "14", "5.33", "0.00", "5.33", "17.16"),
    ("2041", "15", "7.46", "0.00", "7.46", "24.62"),
    ("2042", "16", "3.32", "0.00", "3.32", "27.94"),
    ("2043", "17", "6.15", "0.00", "6.15", "34.10"),
    ("2044", "18", "4.27", "0.00", "4.27", "38.37"),
    ("2045", "19", "6.07", "0.00", "6.07", "44.44"),
    ("2046", "20", "4.70", "0.00", "4.70", "49.13"),
    ("2047", "21", "8.01", "0.00", "8.01", "57.14"),
    ("2048", "22", "3.96", "0.00", "3.96", "61.10"),
    ("2049", "23", "5.27", "0.00", "5.27", "66.37"),
    ("2050", "24", "4.09", "0.00", "4.09", "70.46"),
    ("2051", "25", "3.96", "0.00", "3.96", "74.43"),
    ("2052", "26", "3.63", "0.00", "3.63", "78.06"),
    ("2053", "27", "3.88", "0.00", "3.88", "81.94"),
    ("2054", "28", "4.67", "0.00", "4.67", "86.61"),
    ("2055", "29", "3.00", "0.00", "3.00", "89.61"),
    ("2056", "30", "3.14", "0.25", "3.39", "93.00"),
    ("2057", "31", "1.52", "0.24", "1.76", "94.75"),
    ("2058", "32", "2.69", "0.19", "2.87", "97.63"),
    ("2059", "33", "1.18", "4.46", "5.64", "103.27"),
    ("2060", "34", "2.11", "4.86", "6.97", "110.23"),
    ("2061", "35", "1.48", "4.64", "6.12", "116.35"),
    ("2062", "36", "0.73", "4.43", "5.16", "121.52"),
    ("2063", "37", "1.41", "4.31", "5.72", "127.24"),
    ("2064", "38", "0.44", "4.24", "4.68", "131.92"),
    ("2065", "39", "0.36", "4.13", "4.49", "136.41"),
    ("2066", "40", "0.23", "4.08", "4.31", "140.72"),
    ("2067", "41", "0.18", "3.95", "4.12", "144.85"),
    ("2068", "42", "0.12", "3.85", "3.96", "148.81"),
    ("2069", "43", "0.02", "4.05", "4.08", "152.89"),
    ("2070", "44", "0.01", "3.91", "3.92", "156.81"),
    ("2071", "45", "0.00", "4.18", "4.18", "160.99"),
    ("2072", "46", "0.00", "4.36", "4.36", "165.35"),
    ("2073", "47", "0.00", "5.08", "5.08", "170.43"),
    ("2074", "48", "0.00", "4.64", "4.64", "175.07"),
    ("2075", "49", "0.00", "4.98", "4.98", "180.05"),
    ("2076", "50", "0.00", "4.65", "4.65", "184.69"),
    ("2077", "51", "0.00", "4.41", "4.41", "189.10"),
    ("2078", "52", "0.00", "4.37", "4.37", "193.48"),
    ("2079", "53", "0.00", "4.44", "4.44", "197.92"),
    ("2080", "54", "0.00", "5.10", "5.10", "203.02"),
    ("2081", "55", "0.00", "4.45", "4.45", "207.47"),
    ("2082", "56", "0.00", "4.92", "4.92", "212.39"),
    ("2083", "57", "0.00", "4.58", "4.58", "216.98"),
    ("2084", "58", "0.00", "4.90", "4.90", "221.87"),
    ("2085", "59", "0.00", "4.38", "4.38", "226.25"),
    ("2086", "60", "0.00", "4.28", "4.28", "230.53"),
    ("2087", "61", "0.00", "4.58", "4.58", "235.11"),
    ("2088", "62", "0.00", "4.29", "4.29", "239.39"),
    ("2089", "63", "0.00", "4.28", "4.28", "243.67"),
    ("2090", "64", "0.00", "4.37", "4.37", "248.04"),
    ("2091", "65", "0.00", "4.44", "4.44", "252.48"),
    ("2092", "66", "0.00", "4.58", "4.58", "257.06"),
    ("2093", "67", "0.00", "4.91", "4.91", "261.97"),
    ("2094", "68", "0.00", "4.84", "4.84", "266.81"),
    ("2095", "69", "0.00", "4.67", "4.67", "271.48"),
    ("2096", "70", "0.00", "4.56", "4.56", "276.04"),
    ("2097", "71", "0.00", "4.62", "4.62", "280.66"),
    ("2098", "72", "0.00", "4.55", "4.55", "285.21"),
    ("2099", "73", "0.00", "4.50", "4.50", "289.71"),
    ("2100", "74", "0.00", "4.48", "4.48", "294.19"),
    ("2101", "75", "0.00", "4.44", "4.44", "298.63"),
    ("2102", "76", "0.00", "4.46", "4.46", "303.09"),
    ("2103", "77", "0.00", "4.72", "4.72", "307.81"),
    ("2104", "78", "0.00", "4.44", "4.44", "312.25"),
    ("2105", "79", "0.00", "4.73", "4.73", "316.98"),
    ("2106", "80", "0.00", "4.52", "4.52", "321.50"),
    ("2107", "81", "0.00", "4.50", "4.50", "326.00"),
    ("2108", "82", "0.00", "4.43", "4.43", "330.43"),
    ("2109", "83", "0.00", "4.52", "4.52", "334.95"),
    ("2110", "84", "0.00", "4.51", "4.51", "339.45"),
    ("2111", "85", "0.00", "4.46", "4.46", "343.91"),
    ("2112", "86", "0.00", "4.57", "4.57", "348.49"),
    ("2113", "87", "0.00", "4.68", "4.68", "353.16"),
    ("2114", "88", "0.00", "4.77", "4.77", "357.93"),
    ("2115", "89", "0.00", "4.54", "4.54", "362.47"),
    ("2116", "90", "0.00", "4.57", "4.57", "367.04"),
    ("2117", "91", "0.00", "4.53", "4.53", "371.57"),
    ("2118", "92", "0.00", "4.53", "4.53", "376.10"),
    ("2119", "93", "0.00", "4.51", "4.51", "380.61"),
    ("2120", "94", "0.00", "4.48", "4.48", "385.09"),
    ("2121", "95", "0.00", "4.68", "4.68", "389.77"),
    ("2122", "96", "0.00", "4.48", "4.48", "394.25"),
    ("2123", "97", "0.00", "4.63", "4.63", "398.87"),
    ("2124", "98", "0.00", "4.54", "4.54", "403.41"),
    ("2125", "99", "0.00", "4.50", "4.50", "407.91"),
    ("2126", "100", "0.00", "4.53", "4.53", "412.44"),
)

#tabla(
  encabezados: ("Año calendario", "Año proj.", "Gen. Actual (G1)", "Reemplazos (G2)", "Total anual", "Acumulado"),
  filas: filas_anexo_ii,
  titulo: "Detalle anual de jubilaciones esperadas con derecho a pensión (2026–2126)",
  fuente: "Proyección demográfica anual del modelo actuarial de OLS.",
  anchos: (1.0fr, 0.7fr, 1.0fr, 1.0fr, 0.9fr, 0.9fr),
  alineacion: (x, y) => if x <= 1 { left } else { right },
  filas_alerta: (21,),
  filas_total: (100,),
  tamano: 7.4pt,
  espaciado: (x: 6pt, y: 2.6pt),
  divisible: true,
) <tab_anexo_ii>

= Lista numerada de referencias al libro de cálculo y reproducibilidad <anexo_iii>

Cada cálculo, tabla y gráfica de este documento es íntegramente auditable en el libro ejecutivo `valuacion_actuarial_OLS_final.xlsx`, en el cuaderno computacional en Python `proyecto.ipynb` (donde se documentan todas las ecuaciones actuariales mensuales y el procesamiento de las bases crudas) y en los cinco archivos `.csv` de respaldo generados en `resultado/` (`resumen_flujos.csv`, `detalle_gen_actual.csv`, `detalle_reemplazo.csv`, `matriz_reemplazo_activos.csv` y `matriz_reemplazo_pensionados.csv`). A continuación se enlistan en orden numerado las referencias indicadas en superíndice a lo largo del texto:

- *[1]* #box[] <ref_excel_1> Parámetros contractuales, hipótesis financieras, factores de rotación por categoría laboral, perfiles modelo de reemplazo y comparativo de los cinco esquemas de financiamiento: `Parametros!A4:L25` (y panel resumen en `Introduccion!A8:E9`).
- *[2]* #box[] <ref_excel_2> Estadística censal consolidada de población activa y en retiro, rangos observados y distribuciones por edad, género y puesto (100% formulada dinámicamente): `Demografia_y_Poblacion!A4:L30`.
- *[3]* #box[] <ref_excel_3> Resumen por periodo y detalle anual completo de jubilaciones esperadas con derecho a pensión (`2026–2126`): `Jubilaciones_Esperadas!A4:F121`.
- *[4]* #box[] <ref_excel_4> Series anuales consolidadas de masa salarial, aportaciones, egresos por pensión/primas, factores de descuento, nota de conciliación mensual/anual y evolución demográfica a 100 años: `Resumen_Flujos!A1:AI103` (y nota metodológica en `A105:N107`; respaldo CSV: `resultado/resumen_flujos.csv`).
- *[5]* #box[] <ref_excel_5> Cédula individual actualizada al `31/12/2026` para los `341` participantes iniciales, proyección agregada de cohortes de reemplazo y matrices triangulares demográficas (`101 × 101`) por ocupación: hojas `Detalle_Gen_Actual`, `Detalle_Reemplazo`, `Matriz_Reemplazo_Activos` y `Matriz_Reemplazo_Pensionados` (respaldos CSV en `resultado/`).
- *[6]* #box[] <ref_excel_6> Determinación de la Prima Media General (`GAP`), primas generacionales (`AP1` y `AP2`), Balance Actuarial (Anexo I) y cuadro de conciliación entre base anual y mensual: `GAP_y_Balance!A4:J14` (Balance oficial en `A4:E19`).
- *[7]* #box[] <ref_excel_7> Proyección anual de la reserva matemática y diagnóstico de agotamiento bajo condiciones vigentes (`20.00%`): `Reserva_Original!A4:H110`.
- *[8]* #box[] <ref_excel_8> Proyecciones financieras de las alternativas sostenibles: Propuesta 1 (`Reserva_GAP_Variantes!A3:Z138`) y Propuesta 2 (`Reserva_Prima_Escalonada!A4:K119`).

#nota(
  titulo: "Estructura de las 13 hojas del libro valuacion_actuarial_OLS_final.xlsx",
  tipo: "info",
  contenido: [
    El archivo entregado al equipo auditor se organiza en 13 hojas interconectadas mediante fórmulas dinámicas: `Introduccion`, `Parametros`, `Demografia_y_Poblacion`, `Jubilaciones_Esperadas`, `GAP_y_Balance`, `Reserva_Original`, `Reserva_GAP_Variantes`, `Reserva_Prima_Escalonada`, `Resumen_Flujos`, `Detalle_Gen_Actual`, `Detalle_Reemplazo`, `Matriz_Reemplazo_Activos` y `Matriz_Reemplazo_Pensionados`.
  ],
)

= Bitácora de uso de Inteligencia Artificial y prompts de validación <anexo_iv>

#nota(
  titulo: "Declaración explícita de uso de herramientas de Inteligencia Artificial",
  tipo: "conclusion",
  contenido: [
    Para el desarrollo de esta actividad utilizamos exclusivamente modelos de Google mediante dos herramientas: la *plataforma web de Google Gemini* (para consultas técnicas, investigación normativa y revisión conceptual) y *Google Antigravity* (entorno agéntico basado en modelos de Google Gemini para ejecutar y editar código de Python, redactar y compilar el documento en Typst, y construir y editar el libro de cálculo en Excel) con los siguientes propósitos: traducción de matrices actuariales de Excel a Python, auditoría y limpieza de código en el cuaderno computacional, verificación cruzada de fórmulas y generación de gráficas en Excel, investigación normativa mexicana (`NIF D-3`, `LSS`, `LISR`) y maquetación editorial en Typst. Los prompts principales, resultados generados y verificaciones realizadas se documentan a continuación. *Asumimos la responsabilidad del contenido final presentado.*
  ],
)

#nota(
  titulo: "Gobernanza y división de responsabilidades",
  tipo: "info",
  contenido: [
    El equipo actuarial definió de manera directa la lógica demográfica y financiera del plan, los perfiles de empleados modelo, las ecuaciones de reemplazo, las hipótesis actuariales, los objetivos del estudio, la paleta cromática corporativa (azul marino, rosa acento y tonos neutros) y los lineamientos editoriales del informe. La capa de ejecución asistida en Python, estilos de presentación en Excel y maquetación técnica en Typst se apoyó en Google Gemini y Google Antigravity bajo supervisión actuarial continua y verificación numérica independiente de cada cifra reportada.
  ],
)

#ficha_prompt(
  numero: "PROMPT 1",
  etapa: "Google Gemini · Modelación en Python",
  titulo: "Construcción de matrices de reemplazo de futuros activos y jubilados",
  objetivo: "Traducir las reglas actuariales de generación de reemplazo a matrices anuales de 100 años en Python.",
  texto: [
    «Definiendo a 3 empleados modelo, un empleado por cada ocupación: Analista Femenino 32 años, sueldo inicial \$19,000; Gerente Femenino 31 años, sueldo \$21,000; Masculino Director 35 años, sueldo \$35,000. Crearemos las matrices de reemplazo para Python, para futuros activos con 100 años de proyección, siguiendo esta secuencia de la fórmula de Excel: `=SI(Edad_empleado_modelo + año_proyeccion_i - año_proyeccion_j < 65, 1, 0) * SI.ERROR(SI(año_proyeccion_i = año_proyeccion_j, N_ocupacion - (Total_activos_originales_i + suma_fila_reemplazo_i), valor_diagonal_anterior * supervivencia(año_proyeccion_i - año_proyeccion_j, sexo)), 0)`. Para la de futuros jubilados sigue esta secuencia: `=SI(Edad_empleado_modelo + año_proyeccion_i - año_proyeccion_j >= 65, 1, 0) * SI.ERROR(SI(año_proyeccion_i = año_proyeccion_j, N_ocupacion - (Total_activos_originales_i + suma_fila_reemplazo_i), valor_diagonal_anterior * supervivencia(año_proyeccion_i - año_proyeccion_j, sexo)), 0)`.»
  ],
  resultado: [
    Código base en Python para generar matrices triangulares (`101 × 101`) de activos y jubilados de reemplazo por ocupación mediante el método de la diagonal.
  ],
  verificacion: [
    El equipo detectó y corrigió la convención de entrada al 1 de enero (aplicando `12` meses de decremento en el año de ingreso) y validó con `assert` que `A1 + A2 = 327` exactamente al cierre de cada uno de los `100` años.
  ],
)

#ficha_prompt(
  numero: "PROMPT 2",
  etapa: "Google Gemini · Modelación en Python",
  titulo: "Matriz de salarios esperados de reemplazos futuros y jubilados",
  objetivo: "Implementar la proyección salarial de las cohortes de reemplazo replicando el comportamiento matricial de Excel.",
  texto: [
    «Para la matriz de salarios esperados de reemplazos futuros y reemplazos jubilados para Python, sigue esta secuencia: `=SI(Año proyeccion x >= Año proyeccion y, DESREF(salario base (SUELDO MENSUAL * 12), año proyeccion xi - años proyeccion yi, 0, 1, 1), 0) * Matrices XYi`, adjunto una foto de muestra.»
  ],
  resultado: [
    Rutina matricial para escalar salarios anuales al `3.50%` y multiplicar por las cohortes sobrevivientes activas y pensionadas de reemplazo.
  ],
  verificacion: [
    Se verificó contra cálculos manuales que los sueldos censales al `31/10/2026` se capitalizaran `2/12` al `31/12/2026` y se comprobó que cada cohorte devengara exactamente `12` pagos mensuales en su primer año calendario.
  ],
)

#ficha_prompt(
  numero: "PROMPT 3",
  etapa: "Google Antigravity · Cuaderno Python",
  titulo: "Auditoría técnica y mejora de calidad del código en el notebook",
  objetivo: "Revisar la lógica computacional, consistencia actuarial y limpieza del código en el cuaderno de trabajo.",
  texto: [
    «Con base en los archivos adjuntos (bases censales, tabla demográfica, contrato del plan y criterios de evaluación), revisa y mejora la calidad del código en el cuaderno de Python. Verifica que la proyección mensual de probabilidades de salida y supervivencia, los factores de rotación diferenciados por puesto, la regla de reemplazo a grupo abierto, el devengo de primas quinquenales y el cálculo de salarios pensionables promedio de los últimos 60 meses tengan pleno sentido actuarial, estén libres de errores de programación y produzcan series anuales consistentes para exportar.»
  ],
  resultado: [
    Cuaderno técnico en Python modularizado con motor mensual (`1,200` meses), exportación de los cinco archivos `.csv` de respaldo, libro base de insumos y prueba de sensibilidad a factores de rotación.
  ],
  verificacion: [
    Se verificó la igualdad entre la probabilidad anual de supervivencia y el producto de 12 meses, se corrigió el cálculo para evitar acumular trabajadores no elegibles en la matriz de retiro y se concilió al centavo el resumen anual de flujos contra las cédulas individuales.
  ],
)

#ficha_prompt(
  numero: "PROMPT 4",
  etapa: "Google Antigravity · Libro de Excel",
  titulo: "Revisión integral de resultados, fórmulas y suficiencia actuarial del Excel",
  objetivo: "Contrastar los resultados numéricos del libro de cálculo contra los requerimientos técnicos del estudio.",
  texto: [
    «Revisa integralmente el libro de Excel y todos sus resultados frente a los criterios de evaluación y a la guía técnica de valuación adjunta. Verifica que las fórmulas del Balance Actuarial (Anexo I), la Prima Media General (GAP), sus tres variantes de reparto, el esquema de GAP Escalonado y la trayectoria de agotamiento de la reserva coincidan con el cuaderno de Python, e incorpora las tablas de resumen censal, datos generales y jubilaciones esperadas necesarias para respaldar un reporte actuarial completo.»
  ],
  resultado: [
    Libro de cálculo en Excel con 13 hojas interconectadas mediante fórmulas vivas (`GAP = 27.07%`, déficit `-$454.68M`, agotamiento en `2075`, cierre en `$0.00` en `2126`).
  ],
  verificacion: [
    Se corrigió la antigüedad estimada al retiro de pensionados (`41–44` años en lugar de `65–73` desde el alta), se formularon dinámicamente las tablas demográficas, se añadió la conciliación anual/mensual y se recalculó la caché completa en Excel (`0` errores).
  ],
)

#ficha_prompt(
  numero: "PROMPT 5",
  etapa: "Google Antigravity · Libro de Excel",
  titulo: "Capa de personalización visual, orden ejecutivo y corrección de gráficas",
  objetivo: "Aplicar una capa de diseño profesional al Excel delegando la maquetación estética sobre la paleta elegida por el equipo.",
  texto: [
    «Aplica la capa de personalización y diseño ejecutivo al libro de Excel utilizando la paleta de colores definida por el equipo. Reorganiza las pestañas agregando una hoja introductoria de guía al inicio y agrupando las hojas de flujos y detalles al final; separa visualmente las tablas de las propuestas escalonadas, corrige las leyendas defectuosas en todas las gráficas y genera gráficos individuales limpios para el modelo vigente, el GAP y cada una de sus tres variantes de aportación.»
  ],
  resultado: [
    Reordenamiento ejecutivo de las 13 pestañas con una hoja introductoria al inicio, formato corporativo unificado (azul marino y rosa acento) y 14 gráficas limpias sin leyendas defectuosas.
  ],
  verificacion: [
    Se revisaron visualmente los rangos referenciados por cada una de las 14 gráficas y se comprobó que ninguna fórmula o vínculo entre pestañas se rompiera tras la reorganización.
  ],
)

#ficha_prompt(
  numero: "PROMPT 6",
  etapa: "Google Gemini · Redacción y estilo",
  titulo: "Corrección ortográfica y editorial del borrador de objetivos",
  objetivo: "Depurar ortografía, precisión terminológica y congruencia técnica del objetivo general y los objetivos específicos.",
  texto: [
    «Tengo este borrador de mis objetivos, ayuda a corregir mis faltas de ortografías: "Determina el balance actuarial, los años de suficiencia de la reserva con una reserva inicial de 10.5 M, y las tasas de contribución de equilibrio para el plan de pensiones, primas por quinqueño de antigüedad de la OLS, al año 31 de diciembre de 2026, proporcionado por la dirrecion general. Objetivo especifico: 1. Caracterizar a la población evaluada: Audita las bases de las personas activas (327 trabajadores), (14 pensionados). 2. Proyectar flujos y retiros a 100 años: Estimar la masa salarial año con año, las jubilaciones esperadas con derecho a pension y los egresos por pensiones y primas. 3. Elaboración de la Base Actuarial y Calculo del GAP: Contrastar las diferencias denlos activos actuariales frente a las obligaciones futuras al año inicio 31/01/26, y determinar la Prima Media General requerida. 4. Medir los años de suficiencia: Encontrar el año en donde se agota las reservas con la contribución inicial del 8% para los trabajadores y 12% para los colaboradores."»
  ],
  resultado: [
    Versión corregida ortográfica y estilísticamente del objetivo general y los objetivos específicos para la Sección 2 del informe.
  ],
  verificacion: [
    El equipo corrigió dos imprecisiones del borrador original que la corrección puso en evidencia: la fecha focal (`31/12/2026`, no `31/01/26`) y la asignación contractual de cuotas (`8%` empresa y `12%` trabajador, no `8%` trabajadores y `12%` colaboradores).
  ],
)

#ficha_prompt(
  numero: "PROMPT 7",
  etapa: "Google Antigravity · Reporte en Typst",
  titulo: "Estructuración del informe y armonización visual con el libro de Excel",
  objetivo: "Definir el orden de secciones y delegar la maquetación del documento en Typst conservando la identidad gráfica.",
  texto: [
    «Con base en la guía metodológica para reportes actuariales y los resultados validados del libro de cálculo, ordena los aspectos clave del informe (métricas, tablas, gráficas y narrativa) y redacta una versión completa en Typst. Adapta el diseño del documento y las gráficas exportadas para que el informe y el Excel mantengan el mismo nivel de acabado visual, respetando el estilo de tarjetas redondeadas y la paleta de colores seleccionada por el equipo.»
  ],
  resultado: [
    Documento técnico completo en Typst (archivo general de contenido, archivo de plantilla de estilos y archivo de bibliografía) compilado en el reporte PDF final con tarjetas de indicadores, tablas corporativas y gráficas armonizadas con el Excel.
  ],
  verificacion: [
    Se cotejó cada tabla y KPI contra el libro recalculado en Excel, se amplió la explicación del `MCUP` (`NIF D-3`) y de la conciliación de descuento anual/mensual, y se incorporó la sensibilidad cuantitativa a los factores de rotación (`1.00x`).
  ],
)

#ficha_prompt(
  numero: "PROMPT 8",
  etapa: "Google Antigravity · Reporte final",
  titulo: "Revisión de coherencia ejecutiva, claridad terminológica y control de calidad",
  objetivo: "Validar el contenido final para audiencia directiva, depurando notación matemática y corrigiendo elementos gráficos.",
  texto: [
    «Realiza una validación editorial integral del reporte pensando en su entrega a la Dirección General de la empresa cliente: reduce la notación actuarial y matemática excesiva dejando ese detalle en el cuaderno de cálculo; define cada término técnico y financiero antes de su primer uso; sustituye las citas literales a celdas de Excel dentro de textos y tablas por una lista numerada de referencias en superíndice; depura tablas redundantes y corrige cualquier sobreposición de leyendas o desalineación visual en las figuras.»
  ],
  resultado: [
    Versión ejecutiva depurada con referencias numeradas al `Anexo III`, definiciones explícitas de `pp` y `pb`, cajas no divisibles entre páginas y bloque formal de firma en el Dictamen Actuarial.
  ],
  verificacion: [
    Se corrigió el redondeo de primas de antigüedad en la @tab_flujos (`4,065.80M`), el rango de referencia demográfica en el `Anexo III`, la redacción de los 9 años efectivos del Periodo 1 en Prima Escalonada y la inspección página por página del PDF compilado.
  ],
)

]

// ============================================================================
// REFERENCIAS BIBLIOGRÁFICAS
// ============================================================================
#bibliografia("referencias.bib", estilo: "apa", titulo: "Referencias")
