// ============================================================================
// TEMPLATE DE REPORTE ACTUARIAL - PENSIONES Y BENEFICIOS A EMPLEADOS
// Versión: 3.0
// Idioma de documentación: español
// Compatible con Typst 0.13 o posterior (probado en 0.13 y 0.15).
// ============================================================================
//
// PROPÓSITO
// ---------
// Este módulo define el formato visual y las funciones reutilizables para
// preparar reportes actuariales con estética de consultoría y lenguaje visual
// inspirado en las interfaces de Apple: minimalista, de texto alineado a la
// izquierda, con tarjetas de esquinas redondeadas, tipografía de sistema y una
// paleta azul medianoche. El texto es 100 % negro; el color aparece solo en el
// encabezado, el pie de página, las reglas decorativas y los elementos
// destacados (tarjetas, paneles e indicadores). Está pensado para estudiantes y equipos que no conocen Typst:
// las operaciones frecuentes se encapsulan en funciones con parámetros claros.
//
// INICIO RÁPIDO
// -------------
// 1. Coloca este archivo en la misma carpeta que tu documento principal.
// 2. En el archivo principal importa las funciones que utilizarás:
//      #import "template.typ": *
// 3. Activa el formato con:
//      #show: configurar_reporte.with(
//        firma: "NOMBRE DE LA CONSULTORÍA",
//        cliente: "NOMBRE DEL CLIENTE",
//        fecha_valuacion: "31 de diciembre de 2026",
//        fecha_entrega: "15 de enero de 2027",
//      )
// 4. Inserta portada e índice, y después redacta con encabezados normales:
//      #portada(...)
//      #indice()
//      = Primera sección
//      == Subsección
//
// NUMERACIÓN Y REFERENCIAS
// ------------------------
// Los encabezados se numeran automáticamente como 1., 1.1., 1.1.1., etc.
// Para referenciar una tabla, figura, ecuación o encabezado, agrega una
// etiqueta después del elemento (por ejemplo: <tab_reserva>) y menciónala con
// @tab_reserva. Las etiquetas solo pueden contener letras, números, guiones
// y guiones bajos.
//
// FUNCIONES DISPONIBLES
// ---------------------
// - configurar_reporte: aplica tipografía, márgenes, encabezados, pies,
//   numeración y estilos globales.
// - portada: construye la portada minimalista con cliente, título, subtítulo,
//   fechas y firma consultora.
// - indice: genera la tabla de contenido automática.
// - indice_figuras / indice_tablas: índices opcionales (se omiten solos si el
//   documento no tiene figuras o tablas).
// - tabla: tabla con encabezado repetible, título, fuente y formato
//   corporativo. Recibe encabezados y filas como arreglos.
// - imagen: inserta una imagen con título, fuente y texto alternativo.
// - grafico: igual que imagen, pensada para gráficos exportados desde Excel,
//   R, Python u otra herramienta.
// - nota: panel para una observación, advertencia o conclusión.
// - indicador / indicadores: cifras destacadas (KPI) para el resumen
//   ejecutivo.
// - anexos: agrupa secciones con numeración de anexo (A., B., C., ...).
// - bibliografia: bibliografía automática desde un archivo .bib.
//
// NOTAS IMPORTANTES
// -----------------
// * Los nombres de funciones se escriben sin acentos para facilitar su uso.
// * Las funciones con varios datos (tabla, imagen, grafico, nota) reciben los
//   datos NOMBRADOS (por ejemplo: titulo: "..."). En Typst un parámetro
//   posicional no puede escribirse con su nombre, por eso en esas funciones
//   el nombre es obligatorio.
// * Las funciones tabla, imagen y grafico generan figuras numeradas y pueden
//   recibir etiquetas Typst al final de la llamada.
// * Las rutas de archivos (imágenes, .bib) se interpretan relativas a la
//   carpeta donde está template.typ. Las imágenes también pueden entregarse
//   como bytes SVG/PNG/JPG; el ejemplo muestra un SVG embebido en el propio
//   archivo, por lo que no necesita archivos gráficos adicionales.
// * En texto normal, el signo $ abre una fórmula matemática. Para escribir
//   dinero usa \$ (por ejemplo: \$10,500,000). Dentro de cadenas entre
//   comillas ("$10,500,000") no hace falta escaparlo.
// * En fórmulas, las palabras de varias letras se interpretan como variables.
//   Para escribir una sigla o texto usa comillas: $ "VPA" = ... $.
// * La plantilla no calcula reservas: presenta los resultados que el equipo
//   obtenga y documente en sus hojas de cálculo o programas actuariales.
//
// REGISTRO DE CORRECCIONES (v1.0 -> v2.0)
// ---------------------------------------
// Errores de compilación corregidos:
//   1. set heading(above:, below:) no existe: el espaciado de los encabezados
//      se controla con "show heading: set block(above:, below:)".
//   2. tabla, nota e imagen declaraban parámetros posicionales pero se
//      documentaban y llamaban con nombre (titulo:, contenido:, ...). Ahora
//      son parámetros nombrados.
//   3. bibliografia declaraba "archivo" como parámetro nombrado pero se
//      documentaba y llamaba de forma posicional. Ahora acepta ambas formas.
// Errores de diseño o comportamiento corregidos:
//   4. Los índices de figuras y tablas incluían la línea "Fuente: ..." dentro
//      de cada entrada porque la fuente formaba parte del caption. Ahora la
//      fuente va fuera del caption.
//   5. nota e indicador usaban box (elemento en línea): rompían el flujo del
//      párrafo y no se ajustaban bien en grid. Ahora usan block.
//   6. grid(columns: 3) creaba columnas automáticas; los indicadores no
//      repartían el ancho. Se agrega indicadores(), con columnas fr.
//   7. portada usaba set page dentro de un bloque de contenido; ahora usa el
//      elemento page(), que aísla correctamente encabezado, pie y márgenes.
//   8. Los anexos se numeraban como "12.1. Anexo A."; ahora usan A., B., ...
//   9. Los índices vacíos imprimían una página en blanco con solo el título.
//  10. Los hipervínculos y el texto no seguían la regla de texto negro.
//  11. El espaciado entre párrafos era menor que el interlineado.
//  12. Las fórmulas no tenían numeración ni se podían referenciar.
//
// CAMBIOS v2.0 -> v3.0 (rediseño visual)
// --------------------------------------
//   * Paleta azul medianoche de cuatro colores (marino, azul, medio, claro).
//   * Tipografía de sistema Apple (SF Pro) con respaldo en Inter y Helvetica.
//   * Tarjetas redondeadas: tablas, figuras, notas, indicadores y portada.
//   * Texto alineado a la izquierda, sin división de palabras, más aire.
//   * Portada con tarjeta degradada; número de página dentro de una "pastilla".
// ============================================================================

// ---------------------------------------------------------------------------
// PALETA DE COLOR
// ---------------------------------------------------------------------------
// Tres colores base, con una regla de uso tomada de la lógica de
// "de dos que se llevan bien, uno no":
//   * NAVY y BLANCO se llevan bien: son los dos colores dominantes. El navy
//     da estructura (títulos, portada, encabezados de tabla) y el blanco da
//     aire. Las tonalidades de navy (más claras) sirven para fondos y líneas.
//   * HOT PINK no se lleva con los demás: se usa con precaución, solo para
//     destacar lo que el lector no debe pasar por alto (advertencias,
//     pendientes, cifras clave y un punto de acento en la portada). Si
//     aparece en exceso, pierde su función.
// El texto del cuerpo es negro para asegurar legibilidad. Cambia los
// hexadecimales para adaptar el reporte a otra institución.
#let color_navy = rgb("#0F1B3D")
#let color_blanco = rgb("#FFFFFF")
#let color_rosa = rgb("#FF3D8B")
#let color_texto = rgb("#000000")

// Tonalidades derivadas del navy (no son colores nuevos, son el mismo navy
// aclarado). Se usan para jerarquía, fondos y líneas.
#let color_marino = color_navy                 // títulos y cifras
#let color_azul = color_navy                   // acentos y barras
#let color_medio = color_navy.lighten(35%)     // etiquetas y texto secundario
#let color_claro = color_navy.lighten(65%)     // detalles y bordes marcados
#let color_secundario = color_navy.lighten(35%) // encabezado y pie
#let color_borde = color_navy.lighten(82%)     // líneas finas
#let color_fondo = color_navy.lighten(94%)     // fondo de tarjetas y encabezados
#let color_fondo_rosa = color_rosa.lighten(91%) // fondo solo para destacados
#let color_acero = rgb("#315B85")              // acento secundario para series (Mujeres / G1 / Var. 1B)
#let color_petroleo = rgb("#2B796C")           // acento terciario para series (Hombres / G2 / Var. 1C)

// ---------------------------------------------------------------------------
// TIPOGRAFÍA
// ---------------------------------------------------------------------------
// Typst usa la primera fuente disponible de cada lista. SF Pro es la fuente de
// sistema de Apple: descárgala desde developer.apple.com/fonts e instálala
// (en macOS ya puede estar disponible). Si no está instalada se usa Inter y
// después Helvetica Neue, Liberation Sans o Arial.
#let fuente-texto   = ("Helvetica Neue", "Helvetica", "Arial")
#let fuente-titulos = ("Helvetica Neue", "Helvetica", "Arial")
#let fuente-math    = ("New Computer Modern Math",)

// ---------------------------------------------------------------------------
// FUNCIÓN AUXILIAR: titulo_indice (uso interno)
// ---------------------------------------------------------------------------
// Título de una página de índice con el mismo estilo que un encabezado de
// nivel 1, pero sin numeración y sin aparecer en el índice.
#let titulo_indice(texto) = block(width: 100%, above: 0pt, below: 1.3em)[
  #box(width: 1.1cm, height: 4pt, radius: 2pt, fill: color_azul)
  #v(7pt)
  #text(font: fuente-titulos, size: 22pt, weight: "bold", tracking: -0.3pt)[#texto]
]

// ---------------------------------------------------------------------------
// FUNCIÓN: configurar_reporte
// ---------------------------------------------------------------------------
// Qué hace:
//   Aplica el sistema visual del reporte a todo el contenido que se encuentre
//   dentro de la regla #show. Define papel A4, márgenes, fuente, jerarquía de
//   encabezados, estilo de tablas y captions, ecuaciones, encabezado y pie.
//
// Parámetros:
//   doc             Contenido del documento. Typst lo entrega automáticamente
//                   cuando se usa #show: configurar_reporte.with(...).
//   firma            Nombre de la consultora (encabezado de cada página).
//   cliente          Nombre de la empresa cliente (encabezado de cada página).
//   fecha_valuacion  Fecha de valuación (pie de página).
//   fecha_entrega    Fecha de entrega del reporte (pie de página).
//   salto_seccion   Si es true, cada encabezado de nivel 1 inicia en página
//                   nueva. Por defecto es false (flujo continuo).
//
// Ejemplo:
//   #show: configurar_reporte.with(
//     firma: "NOMBRE DE LA CONSULTORÍA",
//     cliente: "NOMBRE DEL CLIENTE",
//     fecha_valuacion: "31 de diciembre de 2026",
//     fecha_entrega: "15 de enero de 2027",
//     salto_seccion: true,
//   )
// ---------------------------------------------------------------------------
#let configurar_reporte(
  doc,
  firma: "NOMBRE DE LA CONSULTORÍA",
  cliente: "NOMBRE DEL CLIENTE",
  fecha_valuacion: "Fecha de valuación",
  fecha_entrega: "Fecha de entrega",
  salto_seccion: false,
) = {
  set document(title: "Reporte actuarial", author: firma)

  // --- Página, encabezado y pie ---------------------------------------------
  // Solo se muestran: consultora, cliente, fechas y número de página.
  set page(
    paper: "a4",
    margin: (top: 2.9cm, bottom: 2.6cm, left: 2.5cm, right: 2.5cm),
    header: {
      set text(font: fuente-texto, size: 8pt, fill: color_secundario)
      grid(
        columns: (1fr, auto),
        column-gutter: 1em,
        align: (left + horizon, right + horizon),
        [#box(width: 6pt, height: 6pt, radius: 1.8pt, fill: color_navy, baseline: 0.5pt)#h(5pt)#text(weight: "semibold", fill: color_navy)[#firma]],
        cliente,
      )
      v(5pt)
      line(length: 100%, stroke: 0.5pt + color_borde)
    },
    footer: context {
      set text(font: fuente-texto, size: 8pt, fill: color_secundario)
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        [Valuación: #fecha_valuacion #h(0.5em) · #h(0.5em) Entrega: #fecha_entrega],
        box(fill: color_fondo, radius: 8pt, inset: (x: 8pt, y: 3.5pt))[
          #text(weight: "semibold", fill: color_navy)[#counter(page).display("1")]
        ],
      )
    },
  )

  // --- Texto y párrafos -----------------------------------------------------
  set text(
    font: fuente-texto,
    size: 10pt,
    fill: color_texto,
    lang: "es",
    region: "MX",
    hyphenate: false,
  )
  set par(justify: false, leading: 0.72em, spacing: 1.2em)
  set list(indent: 0.4em, body-indent: 0.6em, spacing: 0.75em)
  set enum(indent: 0.4em, body-indent: 0.6em, spacing: 0.75em)

  // --- Encabezados ----------------------------------------------------------
  // Typst no acepta above/below en "set heading": se definen sobre el bloque.
  set heading(numbering: "1.", outlined: true)
  show heading: set text(font: fuente-titulos, fill: color_navy)
  show heading.where(level: 1): set text(size: 22pt, weight: "bold", tracking: -0.3pt)
  show heading.where(level: 1): set block(above: 0pt, below: 0pt)
  show heading.where(level: 2): set text(size: 14pt, weight: "bold", tracking: -0.1pt)
  show heading.where(level: 2): set block(above: 1.9em, below: 0.75em)
  show heading.where(level: 3): set text(size: 11.5pt, weight: "semibold")
  show heading.where(level: 3): set block(above: 1.5em, below: 0.6em)
  show heading.where(level: 4): set text(size: 10.5pt, weight: "semibold", style: "italic")
  show heading.where(level: 4): set block(above: 1.3em, below: 0.5em)
  // Los encabezados de nivel 1 llevan una barra redondeada como acento.
  show heading.where(level: 1): it => {
    if salto_seccion { pagebreak(weak: true) }
    block(above: 2.6em, below: 1.1em, width: 100%, sticky: true)[
      #box(width: 1.1cm, height: 4pt, radius: 2pt, fill: color_azul)
      #v(7pt)
      #it
    ]
  }

  // --- Tablas ---------------------------------------------------------------
  // Estilo "lista agrupada": encabezado con fondo suave y líneas finas entre
  // filas. La función tabla coloca la tabla dentro de una tarjeta redondeada.
  set table(
    inset: (x: 9pt, y: 7pt),
    align: (x, y) => if x == 0 { left } else { right },
    fill: (x, y) => if y == 0 { color_fondo } else { none },
    stroke: (x, y) => if y > 0 { (top: 0.4pt + color_borde) } else { none },
  )
  show table: set text(size: 9pt)
  show table: set par(justify: false)
  show table.cell.where(y: 0): set text(font: fuente-titulos, weight: "semibold", size: 8.5pt, fill: color_navy)

  // --- Figuras, tablas y captions -------------------------------------------
  // El título va arriba; la fuente va debajo, fuera del caption, para no
  // contaminar los índices.
  set figure.caption(position: top, separator: [. ])
  set figure(gap: 0.9em)
  show figure: set block(above: 1.6em, below: 1.6em)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  // Por defecto las tablas cortas no se dividen entre páginas para evitar
  // encabezados o líneas de fuente huérfanas (las tablas extensas usan divisible: true).
  show figure.where(kind: table): set block(breakable: false)
  show figure.caption: it => block(width: 100%, sticky: true)[
    #set align(left)
    #set text(font: fuente-titulos, size: 9pt)
    #strong[#text(fill: color_navy)[#it.supplement #context it.counter.display(it.numbering)#it.separator]]#it.body
  ]

  // --- Ecuaciones -----------------------------------------------------------
  set math.equation(numbering: "(1)", supplement: [ecuación])
  // Si Libertinus Math no está instalada, se usa la fuente matemática incluida en Typst.
  show math.equation: set text(font: (..fuente-math, "New Computer Modern Math"))

  // --- Índices y enlaces ----------------------------------------------------
  // Las entradas de nivel 1 del índice general van en negrita.
  show outline.entry.where(level: 1): it => if it.element.func() == heading {
    v(0.35em, weak: true)
    strong(it)
  } else {
    it
  }
  // Las referencias a ecuaciones se muestran como "ecuación (1)".
  show ref: it => {
    let el = it.element
    if el != none and el.func() == math.equation {
      link(el.location())[#el.supplement #context numbering(el.numbering, ..counter(math.equation).at(el.location()))]
    } else {
      it
    }
  }
  // Los enlaces externos se subrayan; las referencias internas no cambian.
  show link: it => if type(it.dest) == str { underline(text(fill: color_navy, it)) } else { it }

  doc
}

// ---------------------------------------------------------------------------
// FUNCIÓN: portada
// ---------------------------------------------------------------------------
// Qué hace:
//   Construye una portada minimalista: una sola isla redondeada con degradado
//   que ocupa casi toda la hoja. Dentro va la marca de la firma (arriba), el
//   cliente, el título y el subtítulo (al centro) y las fechas (abajo).
//   Al terminar, reinicia la numeración visible para que el índice sea la
//   página 1 (la portada no muestra encabezado, pie ni número).
//
// Parámetros:
//   cliente        Nombre de la empresa evaluada.
//   titulo         Título principal del reporte.
//   subtitulo      Descripción breve del alcance del estudio.
//   consultora     Nombre de la firma o equipo consultor.
//   fecha_valuacion  Fecha de valuación del estudio.
//   fecha_entrega    Fecha en que se entrega el reporte.
//   logo           Ruta opcional al logotipo de la firma consultora (none por defecto).
//   logo_ancho     Ancho del logotipo en la portada (3.6cm por defecto).
//
// Ejemplo:
//   #portada(
//     cliente: "Operadora Logística del Sureste",
//     titulo: "Reporte de valuación actuarial",
//     subtitulo: "Pensiones y otros beneficios a empleados",
//     consultora: "NOMBRE DE LA CONSULTORÍA",
//     fecha_valuacion: "31 de diciembre de 2026",
//     fecha_entrega: "15 de enero de 2027",
//   )
// ---------------------------------------------------------------------------
#let portada(
  cliente: "NOMBRE DEL CLIENTE",
  titulo: "Reporte de valuación actuarial",
  subtitulo: "Pensiones y otros beneficios a empleados",
  consultora: "NOMBRE DE LA CONSULTORÍA",
  institucion: none,
  fecha_valuacion: "Fecha de valuación",
  fecha_entrega: "Fecha de entrega",
  logo: none,
  logo_ancho: 3.6cm,
) = {
  // Sin encabezado ni pie: la portada es una sola isla redondeada.
  page(
    margin: 1.1cm,
    header: none,
    footer: none,
  )[
    #set par(justify: false)
    #set text(font: fuente-texto, fill: color_texto, hyphenate: false)

    #block(
      width: 100%,
      height: 100%,
      radius: 28pt,
      clip: true,
      inset: (x: 2.2cm, top: 2.2cm, bottom: 2.2cm),
      fill: color_navy,
    )[
      #set text(fill: color_blanco)
      #place(top + right, dx: 4.4cm, dy: -4.6cm, circle(radius: 5.2cm, fill: color_blanco.transparentize(93%)))
      #place(bottom + left, dx: -2.6cm, dy: 3.6cm, circle(radius: 3.6cm, fill: color_blanco.transparentize(95%)))

      #stack(
        dir: ttb,
        // Marca de la firma consultora (logotipo en tarjeta blanca o texto con acento rosa).
        if logo != none {
          box(
            fill: color_blanco,
            radius: 12pt,
            inset: (x: 14pt, y: 10pt),
            image(logo, width: logo_ancho),
          )
        } else {
          box(width: 9pt, height: 9pt, radius: 2.5pt, fill: color_rosa, baseline: 1pt)
          h(5pt)
          text(font: fuente-titulos, weight: "semibold", size: 10pt)[#consultora]
        },
        v(1fr),
        align(left)[
          #text(font: fuente-titulos, size: 9pt, weight: "semibold", fill: color_blanco.transparentize(30%))[Cliente]
          #v(4pt)
          #text(font: fuente-titulos, size: 14pt, weight: "medium")[#cliente]
          #v(1.1cm)
          #text(font: fuente-titulos, size: 36pt, weight: "bold", tracking: -0.8pt, top-edge: "cap-height")[#titulo]
          #v(0.5cm)
          #text(font: fuente-titulos, size: 13pt, fill: color_blanco.transparentize(15%))[#subtitulo]
        ],
        v(1fr),
        ..if institucion != none {
          (
            text(font: fuente-titulos, size: 9pt, weight: "medium", fill: color_blanco.transparentize(18%))[
              #institucion
            ],
            v(10pt),
          )
        } else { () },
        text(font: fuente-titulos, size: 9.5pt, weight: "semibold", fill: color_blanco.transparentize(20%))[
          Fecha de valuación: #fecha_valuacion #h(1.2em) · #h(1.2em) Fecha de entrega: #fecha_entrega
        ],
      )
    ]
  ]
  // La siguiente página (normalmente el índice) se numera como página 1.
  counter(page).update(1)
}

// ---------------------------------------------------------------------------
// FUNCIÓN: indice
// ---------------------------------------------------------------------------
// Qué hace:
//   Inserta una tabla de contenido construida automáticamente con los
//   encabezados del documento. La numeración, los títulos y las páginas se
//   actualizan cuando el documento se recompila.
//
// Parámetros:
//   titulo       Texto que encabeza el índice.
//   profundidad  Nivel máximo de encabezados incluidos (1, 2 o 3).
//
// Ejemplo:
//   #indice(titulo: "Contenido", profundidad: 3)
//
// Importante: usa los encabezados de Typst (=, ==, ===). No escribas a mano
// el número de cada sección; la plantilla lo genera automáticamente.
// ---------------------------------------------------------------------------
#let indice(titulo: "Contenido", profundidad: 3) = {
  titulo_indice(titulo)
  block(width: 100%)[
    #set text(size: 9.2pt)
    #set par(leading: 0.52em, spacing: 0.58em)
    #show outline.entry.where(level: 1): it => if it.element.func() == heading {
      v(0.18em, weak: true)
      strong(it)
    } else {
      it
    }
    #outline(title: none, depth: profundidad, indent: 1.2em)
  ]
  pagebreak(weak: true)
}

// ---------------------------------------------------------------------------
// FUNCIONES: indice_figuras e indice_tablas
// ---------------------------------------------------------------------------
// Qué hacen:
//   Crean índices separados para figuras/gráficos y tablas. Son opcionales.
//   Si el documento no tiene ese tipo de elementos, no imprimen nada.
//
// Parámetros:
//   salto  Si es true (por defecto) el índice termina con salto de página.
//          Usa salto: false en el primero para que ambos compartan página.
//
// Ejemplos:
//   #indice_figuras(salto: false)
//   #indice_tablas()
// ---------------------------------------------------------------------------
#let indice_figuras(salto: true) = context {
  if query(figure.where(kind: image)).len() > 0 {
    titulo_indice[Índice de figuras]
    outline(title: none, target: figure.where(kind: image))
    if salto { pagebreak(weak: true) } else { v(1.6em) }
  }
}

#let indice_tablas(salto: true) = context {
  if query(figure.where(kind: table)).len() > 0 {
    titulo_indice[Índice de tablas]
    outline(title: none, target: figure.where(kind: table))
    if salto { pagebreak(weak: true) } else { v(1.8em) }
  }
}

// ---------------------------------------------------------------------------
// FUNCIÓN AUXILIAR: ref_excel y ref_nota (referencias trazables al Excel)
// ---------------------------------------------------------------------------
#let ref_excel(ubicacion) = box(
  fill: color_fondo,
  stroke: 0.5pt + color_borde,
  radius: 4pt,
  inset: (x: 4.5pt, y: 1.5pt),
  baseline: 1pt,
  text(font: fuente-texto, size: 7.5pt, weight: "medium", fill: color_medio)[Excel: #ubicacion],
)

#let ref_nota(n) = link(label("ref_excel_" + str(n)))[#text(size: 7.5pt, weight: "semibold", fill: color_acero, baseline: -0.35em)[\[#n\]]]

// ---------------------------------------------------------------------------
// FUNCIÓN AUXILIAR: nota_fuente (uso interno)
// ---------------------------------------------------------------------------
// Línea de fuente que se coloca debajo de una tabla o figura.
#let nota_fuente(fuente) = if fuente != none {
  block(width: 100%, above: 0.7em, below: 0pt)[
    #set align(left)
    #set par(justify: false)
    #text(size: 8pt, fill: color_medio)[Fuente: #fuente]
  ]
}

// ---------------------------------------------------------------------------
// FUNCIÓN AUXILIAR PARA TABLAS: convertir_celda
// ---------------------------------------------------------------------------
// Convierte cadenas y números en contenido de texto, manteniendo intacto el
// contenido Typst (por ejemplo, fórmulas o texto con formato) que se reciba.
#let convertir_celda(valor) = {
  if type(valor) == str or type(valor) == int or type(valor) == float {
    text(str(valor))
  } else {
    valor
  }
}

// ---------------------------------------------------------------------------
// FUNCIÓN: tabla
// ---------------------------------------------------------------------------
// Qué hace:
//   Crea una tabla numerada con título (arriba) y fuente opcional (abajo). La
//   primera fila se marca como encabezado y se repite automáticamente cuando
//   la tabla ocupa más de una página. La tabla ocupa todo el ancho de texto;
//   la primera columna va a la izquierda y las siguientes a la derecha, lo
//   que facilita leer importes y porcentajes.
//
// Parámetros (todos nombrados):
//   encabezados  Arreglo con los nombres de las columnas.
//   filas        Arreglo de arreglos; cada fila debe tener el mismo número de
//                elementos que encabezados.
//   titulo       Título descriptivo de la tabla (obligatorio).
//   fuente       Fuente de los datos. Es opcional; por ejemplo, "Cálculo propio".
//   anchos       Anchos de columnas (por ejemplo, (2fr, 1fr, 1fr)). Por
//                defecto todas las columnas miden lo mismo.
//   alineacion   Alineación general o función de alineación. Por defecto la
//                primera columna va a la izquierda y las demás a la derecha.
//                Para tablas con varias columnas descriptivas, usa
//                alineacion: left.
//
// Ejemplo:
//   #tabla(
//     encabezados: ("Concepto", "Valor"),
//     filas: (
//       ("Reserva inicial", "$10,500,000"),
//       ("Aportación patronal", "8% del salario mensual"),
//     ),
//     titulo: "Datos base del ejercicio",
//     fuente: "Enunciado del proyecto",
//   ) <tab_datos>
//
// Después puedes escribir: "Los datos se resumen en @tab_datos".
// ---------------------------------------------------------------------------
#let tabla(
  encabezados: (),
  filas: (),
  titulo: none,
  fuente: none,
  anchos: auto,
  alineacion: auto,
  filas_total: (),
  filas_alerta: (),
  tamano: 9pt,
  espaciado: (x: 9pt, y: 7pt),
  divisible: false,
) = {
  let numero_columnas = encabezados.len()
  if numero_columnas == 0 {
    panic("La función tabla necesita al menos un encabezado (parámetro encabezados).")
  }
  if titulo == none {
    panic("La función tabla necesita un título (parámetro titulo).")
  }
  let celdas = ()
  for (row_idx, fila) in filas.enumerate() {
    if fila.len() != numero_columnas {
      panic("Una fila no tiene el mismo número de columnas que el encabezado.")
    }
    let es_alerta = row_idx in filas_alerta
    let es_total = row_idx in filas_total
    for valor in fila {
      let c = convertir_celda(valor)
      if es_alerta {
        celdas.push(text(weight: "semibold", fill: color_rosa)[#c])
      } else if es_total {
        celdas.push(text(weight: "semibold", fill: color_navy)[#c])
      } else {
        celdas.push(c)
      }
    }
  }
  let encabezado_formateado = encabezados.map(valor => convertir_celda(valor))
  let alineacion_final = if alineacion == auto {
    (x, y) => if x == 0 { left } else { right }
  } else {
    alineacion
  }
  let fig = figure(
    block(width: 100%, radius: 10pt, clip: true, stroke: 0.6pt + color_borde, breakable: divisible)[
      #show table: set text(size: tamano)
      #table(
        columns: if anchos == auto { (1fr,) * numero_columnas } else { anchos },
        align: alineacion_final,
        inset: espaciado,
        fill: (x, y) => if y == 0 { color_fondo } else if (y - 1) in filas_alerta { color_fondo_rosa } else if (y - 1) in filas_total { color_fondo } else { none },
        table.header(..encabezado_formateado, repeat: true),
        ..celdas,
        // La fuente es el pie de la tabla (no se repite en cada página), así
        // nunca queda separada de la última fila.
        ..if fuente != none {
          (table.footer(
            repeat: false,
            table.cell(
              colspan: numero_columnas,
              fill: color_fondo,
              inset: (x: 9pt, y: 6pt),
              align: left,
              text(size: 8pt, weight: "regular", fill: color_medio)[Fuente: #fuente],
            ),
          ),)
        } else {
          ()
        },
      )
    ],
    caption: titulo,
    kind: table,
    supplement: [Tabla],
  )
  if divisible {
    [
      #show figure.where(kind: table): set block(breakable: true)
      #fig
    ]
  } else {
    fig
  }
}

// ---------------------------------------------------------------------------
// FUNCIÓN: imagen
// ---------------------------------------------------------------------------
// Qué hace:
//   Inserta una imagen centrada y ajustada a su proporción, dentro de una
//   figura numerada. Genera un título (arriba) y permite declarar su fuente
//   (abajo) y un texto alternativo para accesibilidad.
//
// Parámetros:
//   origen  Ruta del archivo (PNG, JPG/JPEG, SVG o GIF) o bytes de una imagen
//           (único parámetro posicional).
//   titulo  Descripción que aparece en el título de la figura (obligatorio).
//   alt     Descripción alternativa de la imagen para lectores de pantalla.
//   fuente  Procedencia de la imagen; es opcional.
//   ancho   Ancho relativo al área de texto; por defecto el 92 %.
//
// Ejemplo:
//   #imagen(
//     "imagenes/esquema-beneficios.svg",
//     titulo: "Esquema general de prestaciones",
//     alt: "Diagrama de las prestaciones del plan",
//     fuente: "Elaboración propia",
//     ancho: 85%,
//   ) <fig_esquema>
// ---------------------------------------------------------------------------
#let imagen(
  origen,
  titulo: none,
  alt: "Imagen del reporte",
  fuente: none,
  ancho: 92%,
) = {
  if titulo == none {
    panic("La función imagen necesita un título (parámetro titulo).")
  }
  figure(
    block(breakable: false)[
      #block(width: 100%, radius: 12pt, clip: true, stroke: 0.6pt + color_borde, inset: 10pt)[
        #align(center, image(origen, width: ancho, alt: alt))
      ]
      #nota_fuente(fuente)
    ],
    caption: titulo,
    kind: image,
    supplement: [Figura],
  )
}

// ---------------------------------------------------------------------------
// FUNCIÓN: grafico
// ---------------------------------------------------------------------------
// Qué hace:
//   Inserta un gráfico exportado desde Excel, R, Python u otro programa. Su
//   comportamiento es equivalente a imagen, pero el nombre ayuda a distinguir
//   gráficos estadísticos de fotografías, diagramas o ilustraciones.
//
// Parámetros:
//   origen  Ruta o bytes de la imagen del gráfico (posicional).
//   titulo  Título del gráfico (obligatorio).
//   alt     Descripción de lo que muestra el gráfico.
//   fuente  Fuente de los datos o nota de elaboración.
//   ancho   Ancho relativo al área de texto.
//
// Ejemplo:
//   #grafico(
//     "graficos/jubilaciones-por-anio.png",
//     titulo: "Jubilaciones esperadas por año",
//     alt: "Barras con el número de jubilaciones por año",
//     fuente: "Proyección actuarial",
//   ) <fig_jubilaciones>
// ---------------------------------------------------------------------------
#let grafico(
  origen,
  titulo: none,
  alt: "Gráfico estadístico",
  fuente: none,
  ancho: 92%,
) = imagen(
  origen,
  titulo: titulo,
  alt: alt,
  fuente: fuente,
  ancho: ancho,
)

// ---------------------------------------------------------------------------
// FUNCIÓN: nota
// ---------------------------------------------------------------------------
// Qué hace:
//   Presenta una nota destacada dentro de una tarjeta redondeada con etiqueta. Se utiliza para explicar una limitación, advertencia, supuesto,
//   interpretación o conclusión sin interrumpir el texto principal.
//
// Parámetros (todos nombrados):
//   titulo     Encabezado corto de la nota.
//   contenido  Cuerpo de la nota. Se escribe como contenido Typst entre [ ].
//   tipo       "info" o "conclusion" (navy) y "advertencia" (rosa, única nota
//              destacada). Cada tipo lleva su etiqueta en pastilla.
//
// Ejemplo:
//   #nota(
//     titulo: "Alcance de la información",
//     tipo: "advertencia",
//     contenido: [Las probabilidades de decremento deben cargarse desde el
//       archivo demográfico entregado para el proyecto.],
//   )
// ---------------------------------------------------------------------------
#let nota(titulo: "", contenido: [], tipo: "info") = {
  if tipo not in ("info", "advertencia", "conclusion") {
    panic("El tipo de nota debe ser \"info\", \"advertencia\" o \"conclusion\".")
  }
  // "info" y "conclusion" usan navy; "advertencia" es la única nota rosa:
  // avisa al lector de algo que debe revisar antes de usar el reporte.
  let (fondo, acento, etiqueta) = if tipo == "advertencia" {
    (color_fondo_rosa, color_rosa, "ADVERTENCIA")
  } else if tipo == "conclusion" {
    (color_fondo, color_navy, "CONCLUSIÓN")
  } else {
    (color_fondo, color_navy.lighten(35%), "NOTA")
  }
  block(
    width: 100%,
    above: 1.3em,
    below: 1.3em,
    inset: (x: 14pt, y: 12pt),
    radius: 12pt,
    fill: fondo,
    breakable: false,
  )[
    #set par(justify: false)
    #set text(size: 9.5pt)
    #grid(
      columns: (auto, 1fr),
      column-gutter: 8pt,
      align: horizon,
      box(fill: acento, radius: 6pt, inset: (x: 6pt, y: 3pt))[
        #text(font: fuente-titulos, size: 6.5pt, weight: "bold", tracking: 0.6pt, fill: color_blanco)[#etiqueta]
      ],
      text(font: fuente-titulos, weight: "semibold", size: 10pt, fill: color_navy)[#titulo],
    )
    #v(8pt)
    #contenido
  ]
}

// ---------------------------------------------------------------------------
// FUNCIÓN: ficha_prompt
// ---------------------------------------------------------------------------
// Presenta una tarjeta redondeada para documentar un prompt utilizado en la
// modelación, validación técnica o diseño del estudio y del reporte.
// ---------------------------------------------------------------------------
#let ficha_prompt(
  numero: "",
  etapa: "",
  titulo: "",
  objetivo: "",
  texto: [],
  resultado: none,
  verificacion: none,
) = {
  block(
    width: 100%,
    above: 0.65em,
    below: 0.65em,
    inset: (x: 13pt, y: 8.5pt),
    radius: 11pt,
    fill: color_fondo,
    breakable: false,
  )[
    #set par(justify: false)
    #grid(
      columns: (auto, 1fr),
      column-gutter: 8pt,
      align: horizon,
      box(fill: color_navy, radius: 6pt, inset: (x: 6pt, y: 3pt))[
        #text(font: fuente-titulos, size: 6.5pt, weight: "bold", tracking: 0.6pt, fill: color_blanco)[#numero]
      ],
      text(font: fuente-titulos, weight: "semibold", size: 9.6pt, fill: color_navy)[#titulo],
    )
    #if etapa != "" or objetivo != "" {
      v(4pt)
      text(size: 8.4pt, fill: color_medio)[
        #if etapa != "" { strong[#etapa] }
        #if etapa != "" and objetivo != "" [ · ]
        #if objetivo != "" { objetivo }
      ]
    }
    #v(6pt)
    #block(
      width: 100%,
      inset: (x: 10pt, y: 8pt),
      radius: 8pt,
      fill: color_blanco,
      stroke: 0.5pt + color_borde,
    )[
      #set text(size: 8.5pt, fill: color_texto)
      #set par(leading: 0.60em)
      #texto
    ]
    #if resultado != none or verificacion != none {
      v(5pt)
      grid(
        columns: if resultado != none and verificacion != none { (1fr, 1fr) } else { (1fr,) },
        column-gutter: 7pt,
        ..if resultado != none {
          (block(
            width: 100%,
            inset: (x: 9pt, y: 7pt),
            radius: 7pt,
            fill: color_blanco,
            stroke: 0.5pt + color_borde,
          )[
            #set text(size: 8.1pt, fill: color_texto)
            #set par(leading: 0.58em)
            #text(font: fuente-titulos, size: 7.5pt, weight: "bold", fill: color_navy)[Resultado generado]\
            #resultado
          ],)
        } else { () },
        ..if verificacion != none {
          (block(
            width: 100%,
            inset: (x: 9pt, y: 7pt),
            radius: 7pt,
            fill: color_blanco,
            stroke: 0.5pt + color_acero.lighten(45%),
          )[
            #set text(size: 8.1pt, fill: color_texto)
            #set par(leading: 0.58em)
            #text(font: fuente-titulos, size: 7.5pt, weight: "bold", fill: color_acero)[Verificación / corrección actuarial]\
            #verificacion
          ],)
        } else { () },
      )
    }
  ]
}

// ---------------------------------------------------------------------------
// FUNCIÓN: indicador
// ---------------------------------------------------------------------------
// Qué hace:
//   Muestra una cifra destacada (KPI) dentro de una tarjeta redondeada. Es útil en
//   el resumen ejecutivo para destacar reserva, población, tasa de
//   contribución u otros resultados relevantes.
//
// Parámetros:
//   etiqueta  Nombre corto del indicador.
//   valor     Cifra, porcentaje o dato principal.
//   detalle   Aclaración opcional (por ejemplo, fecha o unidad).
//   destacado Si es true, la cifra se resalta en rosa. Úsalo solo para el
//             dato que el lector más debe ver (por ejemplo, la reserva).
//
// Úsala dentro de indicadores() para repartir el ancho automáticamente.
// ---------------------------------------------------------------------------
#let indicador(etiqueta, valor, detalle: none, destacado: false, tamano_valor: 18pt) = block(
  width: 100%,
  inset: (x: 13pt, y: 12pt),
  radius: 14pt,
  fill: if destacado { color_fondo_rosa } else { color_fondo },
  stroke: if destacado { 0.8pt + color_rosa } else { none },
  text(font: fuente-titulos, stack(
    dir: ttb,
    spacing: 7pt,
    text(size: 7.5pt, weight: "semibold", fill: color_medio)[#etiqueta],
    text(size: tamano_valor, weight: "bold", fill: if destacado { color_rosa } else { color_navy })[#valor],
    ..if detalle != none { (text(size: 7.8pt, fill: color_medio)[#detalle],) } else { () },
  )),
)

// ---------------------------------------------------------------------------
// FUNCIÓN: indicadores
// ---------------------------------------------------------------------------
// Qué hace:
//   Coloca varios indicadores en una fila de columnas del mismo ancho (usa
//   fr, no columnas automáticas, para que cada KPI ocupe su parte del ancho).
//
// Ejemplo:
//   #indicadores(
//     indicador("Reserva inicial", "$10.5 millones", detalle: "Dato del enunciado"),
//     indicador("Aportación patronal", "8%", detalle: "Del salario mensual"),
//     indicador("Aportación laboral", "12%", detalle: "Del salario mensual"),
//   )
// ---------------------------------------------------------------------------
#let indicadores(..elementos) = {
  let lista = elementos.pos()
  block(width: 100%, above: 1.2em, below: 1.2em)[
    #grid(columns: (1fr,) * lista.len(), column-gutter: 10pt, ..lista)
  ]
}

// ---------------------------------------------------------------------------
// FUNCIÓN: anexos
// ---------------------------------------------------------------------------
// Qué hace:
//   Agrupa secciones de anexos. Dentro del bloque, los encabezados de nivel 1
//   se numeran A., B., C., ... y los de nivel 2 como A.1., A.2., ... La
//   numeración de las secciones anteriores no se modifica. Al referenciarlos
//   con @etiqueta aparecen como "Anexo A".
//
// Ejemplo:
//   #anexos[
//     = Resumen de bases de datos
//     Texto del anexo A.
//     = Tablas de decremento
//     Texto del anexo B.
//   ]
// ---------------------------------------------------------------------------
#let anexos(cuerpo) = {
  pagebreak(weak: true)
  counter(heading).update(0)
  set heading(
    numbering: (..nums) => {
      let p = nums.pos()
      if p.len() == 1 {
        "Anexo " + numbering("I.", p.first())
      } else {
        numbering("I.1.", ..p)
      }
    },
    supplement: [Anexo],
  )
  cuerpo
}

// ---------------------------------------------------------------------------
// FUNCIÓN: bibliografia
// ---------------------------------------------------------------------------
// Qué hace:
//   Genera una bibliografía automática a partir de un archivo BibTeX (.bib).
//   Typst se encarga de ordenar y dar formato a las referencias según el
//   estilo solicitado.
//
// Parámetros:
//   archivo  Ruta al archivo .bib (posicional, opcional). Por defecto
//            "referencias.bib".
//   estilo   Estilo bibliográfico reconocido por Typst, por defecto "apa".
//   titulo   Si se indica, agrega un encabezado sin numerar con ese texto.
//
// Ejemplo:
//   En el texto: "La valuación sigue el criterio descrito en @act2022."
//   Al final:   #bibliografia("referencias.bib", estilo: "apa")
//
// Debes crear y adjuntar el archivo .bib con las fuentes reales que consultes.
// No escribas una referencia ficticia para llenar esta sección.
// ---------------------------------------------------------------------------
#let bibliografia(..args, estilo: "apa", titulo: none) = {
  let archivo = if args.pos().len() > 0 { args.pos().first() } else { "referencias.bib" }
  block(width: 100%, breakable: false)[
    #set par(spacing: 0.8em)
    #show heading.where(level: 1): set block(above: 1.4em, below: 0.8em)
    #if titulo != none { heading(numbering: none)[#titulo] }
    #bibliography(archivo, title: none, style: estilo)
  ]
}
