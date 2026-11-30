# El Gobierno de Sánchez en cifras (2018-2026)

**Elaboración propia.** Balance en datos del periodo de Pedro Sánchez como presidente del Gobierno: cómo han cambiado 74 indicadores oficiales del país entre la toma de posesión (2 de junio de 2018, tras la moción de censura) y las elecciones generales del 29 de noviembre de 2026. No es una evaluación del Gobierno: mide hacia dónde se han movido los datos, con tres comparaciones de contexto (la UE en los mismos años, la tendencia anterior a 2018 y la pandemia), y no atribuye los cambios a nadie. No dice nada sobre el resultado de las elecciones.

Página: `pages/analisis/gobierno-de-sanchez-en-cifras.md` (y sus traducciones en `pages/en|ca|gl|eu/analisis/`).

| Pieza | Fichero |
|---|---|
| Fechas del periodo (una fila, el único sitio con fechas) | `transform/seeds/sanchez_mandato.csv` |
| Indicadores de España en cifras (50) | `transform/seeds/cifras_catalogo.csv` |
| Indicadores añadidos para el balance (24) | `transform/seeds/sanchez_catalogo.csv` |
| Series mensuales y trimestrales (punto de partida y último dato) | `transform/seeds/sanchez_subanual.csv` |
| Tablas europeas por país que no están en `internacional_europa` | `transform/seeds/sanchez_europa_fuentes.csv` |
| Bloques temáticos en cinco idiomas | `transform/seeds/sanchez_temas.csv` |
| Nombres, unidades y motivo del sentido en en, ca, gl, eu | `transform/seeds/cifras_traducciones.csv`, `transform/seeds/sanchez_traducciones.csv` |
| Extracción | macros `cifras_extraer` y `transform/macros/sanchez_extraer.sql` → `stg_sanchez_valores`, `stg_sanchez_periodos`, `stg_sanchez_europa`, `stg_sanchez_catalogo` |
| Serie anual ajustada | `transform/models/marts/sanchez_series.sql` |
| Comparación con la UE | `transform/models/marts/sanchez_europa.sql` |
| Una fila por indicador con el balance | `transform/models/marts/sanchez_indicadores.sql` |
| Recuentos por tema y total | `transform/models/marts/sanchez_balance.sql` |
| Textos en cinco idiomas | `transform/models/marts/sanchez_textos.sql` |
| Pruebas | `transform/models/marts/schema_sanchez.yml`, `transform/seeds/sanchez_seeds.yml`, `transform/tests/sanchez_claves_unicas.sql` |

No hay ingesta propia: todo sale de tablas ya publicadas en `mother.*`.

## Mismo trato para cualquier Gobierno

Las fechas están solo en `sanchez_mandato.csv` (`presidente`, `fecha_inicio`, `fecha_fin`). Todos los modelos calculan con esa fila el punto de partida, el último dato, la tendencia previa, la UE y la pandemia. Para hacer el balance de otro presidente basta con cambiar esa fila; la página toma de ella el nombre y las fechas, y solo hay que revisar los textos fijos de la introducción (que nombran el periodo) y las notas de cada bloque. Los indicadores, su sentido y el umbral de estable son los mismos que en España en cifras y no dependen de quién gobierna.

## Periodo y punto de partida

- **Periodo:** del 2 de junio de 2018 (toma de posesión) al 29 de noviembre de 2026 (elecciones generales). Las Cortes se disolvieron el 6 de octubre de 2026; el periodo se cierra en las elecciones.
- **Punto de partida** (`periodo_partida`): el último periodo **cerrado antes** de la toma de posesión.
  - Series anuales: **2017** (el año 2018 lo comparten dos Gobiernos: cinco meses del anterior y siete de este). Si la serie no tiene 2017, el último año con dato de los tres anteriores (PISA 2015; elecciones generales de 2016).
  - Series mensuales (afiliación, IPC, lista de espera de la dependencia): **mayo de 2018**.
  - Series trimestrales (EPA: paro, paro juvenil, temporalidad): **primer trimestre de 2018** (el segundo trimestre acaba el 30 de junio, ya con el nuevo Gobierno).
- **Último dato** (`periodo_ultimo`): el último periodo terminado, como mucho, en la fecha de fin. En las series anuales, solo años completos (2025 como máximo). Si el último dato publicado es anterior a 2025, la página avisa con «dato hasta» (`dato_hasta`, `cubre_mandato = false`): en ese caso el cambio no cubre todo el periodo.
- Las series mensuales y trimestrales **no están desestacionalizadas** (salvo el IPC, que es una tasa interanual). Por eso se publica además el cambio frente al mismo mes o trimestre del último año con dato (`periodo_mismo`, `valor_mismo`, `dif_mismo`), que va en la descarga CSV.

## Qué se compara

1. **Cambio en el periodo:** `dif = valor_ultimo − valor_partida` (en puntos si es un porcentaje) y `var_pct`. La página enseña uno u otro según la columna `variacion` del catálogo, como en España en cifras.
2. **Resultado (`evolucion`):** mismo método que España en cifras. `cambio_tipico` = mediana de |cambio de un año al siguiente| en toda la serie anual. Si |dif| < cambio_tipico → «Estable»; si no, «Mejora» o «Empeora» según el sentido; neutros → «Sin valoración»; sin punto de partida → «Sin dato». En las series mensuales y trimestrales, `dif` sale de los datos mensuales o trimestrales y el umbral, de la serie anual.
3. **Contexto 1, la UE:** para los indicadores con serie europea comparable, cambio de España y de la UE-27 entre el último año con dato hasta 2017 (como mucho tres años antes) y el último año completo del periodo, con la fuente europea (Eurostat; Transparency International en corrupción percibida). Valor de la UE: el agregado EU27_2020 si la fuente lo da; si no, la media simple de los Estados miembros con dato (al menos 20; columna `ue_media_simple`). `comparacion_ue`: «Mejor que la UE» o «Peor que la UE» si la diferencia entre los dos cambios supera la variación anual típica de la serie europea de España; si no, «Similar a la UE». Se da también el puesto de España en la UE al principio y al final (1 = el mejor según el sentido; en los neutros, el valor más alto).
4. **Contexto 2, la tendencia previa:** el mismo cálculo en un periodo **igual de largo** que acaba en el año de partida (de 2009 a 2017 en la mayoría; más corto si la serie empieza después, con un mínimo de tres años). Da «Mejoraba», «Empeoraba», «Estable», «Sin valoración» o «Sin serie previa». Es solo un dato de inercia: no sirve para atribuir el cambio posterior.
5. **Contexto 3, la pandemia:** valores de 2019, 2020 y 2021 de cada indicador. La página cuenta cuántos indicadores valorables empeoraron (o mejoraron) en 2020 frente a 2019 más que su variación típica y en cuántos el dato de 2021 ya estaba a menos de una variación típica del de 2019.

Los recuentos (mejoran, empeoran, estables; mejor o peor que la UE; mejoraban o empeoraban antes) son solo recuentos: no se suman ni se ponderan los indicadores en una nota.

## Indicadores

Los 50 de España en cifras (`docs/elaboracion-propia/cifras.md`) y 24 más, de tablas publicadas en la ronda de huecos de 2026-11, elegidos porque tienen dato anterior a 2018 y dato reciente y miden áreas que el catálogo de España en cifras no cubría: afiliación a la Seguridad Social, I+D, accidentes de trabajo mortales, salario mínimo, riqueza de los hogares, desahucios, edad de emancipación, gasto en defensa, patrimonio neto de las administraciones, médicos de atención primaria, jóvenes que ni estudian ni trabajan, repetición en la ESO, asuntos judiciales pendientes, precio de la luz, NO₂, residuos y reciclaje, fibra óptica, pobreza que evitan las prestaciones, lista de espera de la dependencia, pobreza energética, brecha salarial de género, empleo de las mujeres y feminicidios. El bloque «Protección social e igualdad» es nuevo; algunos bloques tienen un nombre más amplio que en España en cifras (Seguridad y justicia; Energía, clima y medio ambiente; Movilidad y conectividad).

Sentido: 27 «subir es mejor», 33 «bajar es mejor» y 14 «sin valoración». El criterio y el motivo de cada uno están en la columna `motivo_sentido` de los catálogos y en la sección «Cómo leer esta página». Neutros: crecimiento de la población, fecundidad, población de 65 años o más, población nacida en el extranjero, inflación, precio real de la vivienda, gasto público por habitante, presión fiscal, población reclusa, temperatura frente a la normal, turismos por habitante, salario mínimo, riqueza mediana de los hogares y gasto en defensa.

## Indicadores que se han quedado fuera, y por qué

- **Fondos europeos de recuperación (NGEU/MRR):** no hay dato anterior a 2018 (empiezan en 2021); no se puede medir un cambio.
- **Ciberdelitos:** están en el catálogo, pero se cuentan aparte solo desde 2019; quedan como «Sin dato» y no entran en los recuentos.
- **Actividad del Congreso y de los partidos (leyes aprobadas, iniciativas, financiación):** se miden por legislatura, no por año, y no tienen una serie anual comparable con un punto de partida en 2017.
- **Cita en atención primaria en 24-48 horas:** la serie empieza en 2018.
- **Alumnos por profesor y abandono universitario:** se descartaron para no pasar de 75 indicadores; el sentido de la ratio de alumnos es discutible (no hay objetivo declarado) y el abandono universitario solo llega a 2023.
- **Muertos en carretera a 30 días (DGT):** repite el indicador de muertes en accidentes de tráfico de Eurostat que ya está en el catálogo.
- **Comercio exterior, coste de la vida por ciudades, impuestos por figura y ayudas a familias:** neutros o ya cubiertos por otros indicadores del catálogo (presión fiscal, renta, pobreza).
- **Indicadores territoriales:** el balance es de España. Las comparaciones entre comunidades están en cada página temática.

## Limitaciones

- **Causalidad.** Que un indicador cambie durante un Gobierno no quiere decir que lo haya cambiado el Gobierno: influyen la coyuntura internacional (energía, tipos de interés), la Unión Europea (fondos, normas, objetivos), las comunidades autónomas y decisiones de Gobiernos anteriores. La página lo dice antes de cualquier cifra.
- **Competencias autonómicas.** Sanidad, educación y vivienda las gestionan sobre todo las comunidades autónomas: listas de espera, médicos de atención primaria, profesores, vivienda pública.
- **Pandemia.** 2020 y 2021 distorsionan la actividad, el empleo, la movilidad, el gasto y la deuda. El punto final está varios años después, pero algunos indicadores aún arrastran sus efectos.
- **Último dato desigual.** 22 indicadores tienen el último dato antes de 2025 (la mayoría, 2024; PISA 2022; participación 2023): su cambio no cubre todo el periodo.
- **Series no desestacionalizadas.** La EPA y la afiliación comparan un primer trimestre o un mes de mayo con el último trimestre o mes publicado, que puede ser de otra estación; por eso se publica también el cambio frente al mismo trimestre o mes.
- **Rupturas y cambios de norma.** La EPA cambió de base en 2021; el NO₂ se mide en las estaciones de cada año (cambia el conjunto de estaciones y no hay 2020 completo); la repetición en la ESO baja también porque la LOMLOE cambió las reglas de promoción; los desahucios de 2020-2024 están afectados por las suspensiones del escudo social; el gasto en defensa de las tarjetas sigue el criterio de la OTAN (que incluye partidas fuera del Ministerio de Defensa), y la comparación con la UE usa el de Eurostat (COFOG 02), más bajo.
- **Cifra nacional y europea.** La comparación con la UE usa la cifra de la fuente europea, que puede diferir de la nacional. Donde la fuente no da el agregado de la UE (corrupción percibida, salario mínimo, homicidios, emisiones por habitante), la media es simple, no ponderada por población.
- **Ediciones no anuales.** PISA (2015 frente a 2022), participación electoral (2016 frente a 2023; las elecciones de 2026 aún no están en la serie) y la Encuesta Financiera de las Familias (riqueza, 2017 frente a 2024).
- **Sentido.** Algunos sentidos son discutibles y se pueden revisar: el precio de la luz (bajar es mejor para los hogares, pero no para quien produce), la repetición de curso, los desahucios, el gasto sanitario público por habitante y el patrimonio neto de las administraciones. Los cambios de sentido se anotan en `cifras.md`.
