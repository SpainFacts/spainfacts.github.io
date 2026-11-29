# Igualdad y violencia de género: cálculos propios

**Elaboración propia.** Las páginas [Mujeres y hombres: empleo, salarios y poder](/sociedad/igualdad-de-genero) y [Violencia de género](/sociedad/violencia-de-genero) usan datos oficiales tal como los publican Eurostat, el EIGE, el INE y la Delegación del Gobierno contra la Violencia de Género (DGVG). Algunas cifras no las publica nadie así y las calcula SpainFacts. Este documento explica cómo.

Código: ingesta en `ingestion/genero.py`, modelos en `transform/models/marts/genero_*.sql`.

## 1. De dónde sale la brecha en la ganancia anual: horas frente a salario por hora

Modelo `genero_brecha_descomposicion`.

La Encuesta anual de estructura salarial (INE) da la **ganancia media anual** por trabajador (tabla 28191 para España y comunidades) y la **ganancia media por hora** (tabla 30046), por sexo. La ganancia anual es el salario por hora multiplicado por las horas pagadas en el año, así que el cociente entre mujeres y hombres se descompone exactamente:

    ganancia anual M / ganancia anual H = (ganancia por hora M / ganancia por hora H) × (horas M / horas H)

Las horas pagadas implícitas de cada sexo se obtienen como ganancia anual / ganancia por hora. Con logaritmos el reparto es aditivo:

- brecha total (log) = ln(anual H / anual M)
- parte por salario por hora = ln(hora H / hora M) / brecha total
- parte por horas = ln(horas H / horas M) / brecha total

Las dos partes suman el 100 %. La **brecha en %** sigue la definición de Eurostat: (H − M) / H × 100.

Trampas:

- La ganancia por hora del INE se refiere al mismo universo de asalariados, pero se publica algo después que la anual: se usa solo cuando están los dos datos del mismo año.
- Las "horas" incluyen todo lo que el salario anual tiene y el horario no: pagas extra, complementos, meses del año trabajados. Por eso la parte "por horas" recoge también los contratos que no duran todo el año, no solo la jornada parcial.
- No es una brecha "ajustada": no compara a mujeres y hombres con la misma ocupación, edad o antigüedad.

## 2. La brecha por edad a lo largo del tiempo

Modelo `genero_ganancia_anual` (filas `dimension = 'Edad'`).

Para cada año y tramo de edad de la tabla 28189 del INE: brecha = (ganancia media anual de los hombres − la de las mujeres) / la de los hombres × 100. Los euros se pasan a euros constantes con el deflactor del IPC del INE (`deflactor`, euros del año base). Se descartan los pocos valores negativos o nulos que trae la tabla en tramos con muy pocas observaciones.

## 3. Órdenes de protección denegadas por comunidad y provincia

Modelo `genero_vg_territorio`.

Los anexos territoriales de los Boletines Estadísticos Anuales de la DGVG (2013-2024) dan, para cada comunidad y provincia, las órdenes de protección **incoadas**, **adoptadas**, **denegadas** e **inadmitidas** en el año. Con ellas:

- % denegadas = denegadas / (adoptadas + denegadas) × 100. Se dejan fuera las inadmitidas y las pendientes porque el juzgado no llegó a decidir sobre el fondo.
- diferencia con España = % denegadas del territorio − % denegadas del total de España, en puntos.

Trampas:

- **No hay partido judicial.** El Consejo General del Poder Judicial publica las órdenes por partido judicial solo en tablas interactivas que no se pueden descargar de forma automatizada, y el portal estadístico de la DGVG exige registrarse. Por eso el cálculo llega a provincia, no a partido judicial.
- Algunos boletines repiten en el anexo los datos del año anterior. Para cada territorio, indicador y año se usa el valor del **boletín más reciente** que lo trae.
- Una orden puede pedirse en un año y resolverse en otro; con pocos casos (provincias pequeñas) el porcentaje oscila mucho de un año a otro.

## 4. Víctimas mortales con denuncia previa

Modelo `genero_vg_feminicidios_anual`.

Las fichas estadísticas de víctimas mortales de la DGVG dan, para cada año desde 2012, cuántas mujeres asesinadas habían denunciado antes a su agresor. % con denuncia previa = con denuncia previa / víctimas mortales × 100. Se usa la versión revisada más reciente de cada ficha (las fichas `_act_` sustituyen a las provisionales). El año en curso es provisional.

## 5. Tasas por población

- Víctimas mortales **por millón de mujeres de 15 y más años**: población de mujeres de 15 y más años del propio anexo del boletín de la DGVG (padrón del INE) para 2013-2024; para los años sin anexo, la de `poblacion_territorios` (padrón continuo del INE) del último año disponible.
- Denuncias, órdenes y casos VioGén **por 10.000 mujeres de 15 y más años**, con la misma población.
- Llamadas al 016 en el año = acumulado del boletín del año menos acumulado del boletín anterior.
