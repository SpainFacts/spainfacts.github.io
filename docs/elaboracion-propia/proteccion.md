# Protección social: eficacia de las ayudas, alcance del IMV y beneficiarios por parado

**Elaboración propia.** Tres indicadores de la página [Protección social: ayudas y prestaciones](/sociedad/proteccion-social) que ningún organismo publica tal cual. Todo el cálculo es código abierto: ingesta en `ingestion/proteccion.py` y modelos en `transform/models/marts/proteccion_eficacia.sql`, `proteccion_imv_cobertura.sql` y `proteccion_desempleo_territorio.sql`.

## 1. Puntos de pobreza reducidos por punto de PIB (`proteccion_eficacia.pp_por_punto_pib`)

**Pregunta.** Por cada punto de PIB que un país gasta en ayudas en dinero que no son pensiones, ¿cuántos puntos baja su tasa de riesgo de pobreza?

**Fórmula.**

    reduccion_otras_pp   = tasa de riesgo de pobreza antes de transferencias sociales, con pensiones (ilc_li10)
                         − tasa de riesgo de pobreza después de transferencias (ilc_li02)
    gasto_otras_pib_pct  = prestaciones en dinero (CASH) de enfermedad, discapacidad, familia e hijos,
                           desempleo y exclusión social + todo el gasto en vivienda, en % del PIB (ESSPROS)
    pp_por_punto_pib     = reduccion_otras_pp / gasto_otras_pib_pct

Tasas para toda la población (sexo y edad totales), umbral del 60 % de la mediana de cada país. El gasto es del **año de la renta**, no del de la encuesta: la EU-SILC del año t mide la renta de t − 1, así que se usa el ESSPROS de t − 1. `puesto_ue` ordena a los 27 Estados miembros de mayor a menor (1 = más puntos por punto de PIB). Serie desde 1995 para los países que tienen ambos datos.

**Fuentes.** Eurostat `ilc_li10` y `ilc_li02` (EU-SILC) y las tablas de ESSPROS por función con tipo de prestación (`spr_exp_fsi`, `spr_exp_fdi`, `spr_exp_ffa`, `spr_exp_fun`, `spr_exp_fex`, `spr_exp_fho`), en % del PIB.

**Por qué solo las prestaciones en dinero y sin pensiones.** La renta de la EU-SILC no recoge las prestaciones en especie (sanidad, plazas de guardería, servicios sociales), así que no pueden mover la tasa de pobreza tal como se mide. Las pensiones de vejez y supervivencia ya están dentro de la tasa «antes» de `ilc_li10`, así que su gasto no entra en el denominador. Vivienda entra entera porque en muchos países es una ayuda al alquiler que la encuesta cuenta como renta.

**Resultado (encuesta 2025, renta de 2024).** España: 5,9 puntos con un gasto del 5,2 % del PIB, 1,14 puntos por punto de PIB, puesto 24 de 27. UE-27: 1,37. Irlanda es la primera (4,01) e Italia 1,64.

**Limitaciones.**
- Es un cálculo contable: la tasa «antes de transferencias» resta las ayudas sin suponer que la gente cambiaría de conducta si no existieran.
- Depende de dónde estén los hogares respecto al umbral: si muchos están justo por debajo, poco dinero los saca; si están muy por debajo, la ayuda reduce la intensidad de la pobreza pero no la tasa.
- Las cuentas de ESSPROS y la renta de la EU-SILC no son el mismo universo (la encuesta no cubre a quien vive en instituciones y tiene error muestral).
- En Irlanda la EU-SILC mide los doce meses anteriores a la entrevista, no el año natural anterior.

## 2. Alcance del IMV frente a la población con renta muy baja (`proteccion_imv_cobertura.cobertura_40_pct` y `cobertura_60_pct`)

**Pregunta.** ¿Cuántos beneficiarios del Ingreso Mínimo Vital hay por cada 100 personas que viven por debajo del 40 % (o del 60 %) de la renta mediana española, en cada provincia?

**Fórmula.**

    personas_bajo_40     = bajo_40_pct / 100 × población del padrón (1 de enero del año)
    beneficiarios_imv    = media de los beneficiarios de las nóminas mensuales publicadas del año
    cobertura_40_pct     = beneficiarios_imv / personas_bajo_40 × 100

y lo mismo con el 60 %. Se calcula para España, comunidades y provincias en los años en que hay a la vez Atlas y nómina del IMV (por ahora, 2024, con 11 nóminas: falta julio).

**Fuentes.** INE, Atlas de Distribución de Renta de los Hogares, tabla 53694 (porcentaje de población con ingresos por unidad de consumo por debajo del 40 %, 50 % y 60 % de la mediana nacional); Seguridad Social, estadística del IMV (nómina mensual por provincia); INE, padrón continuo. La tabla 53694 da solo nombres de territorio; se emparejan con los seeds `ine_ccaa_nombres` e `ine_provincias_nombres` más siete variantes (Araba/Álava, Balears, Illes, Coruña, A, Gipuzkoa, Rioja, La, Palmas, Las, Bizkaia).

**Resultado (2024).** En España, 43 beneficiarios por cada 100 personas bajo el 40 % de la mediana y 19 por cada 100 bajo el 60 %. Por provincias va de unos 27 (Barcelona, Illes Balears) a más de 80 (Sevilla).

**Limitaciones.** No es una tasa de cobertura en sentido estricto:
- No son las mismas personas: un hogar que cobra el IMV puede superar el umbral gracias a la propia ayuda (y entonces ya no cuenta en el denominador del Atlas del año siguiente), y muchas personas bajo el umbral no cumplen otros requisitos del IMV (patrimonio, residencia, edad).
- El Atlas parte de datos fiscales (IRPF y prestaciones registradas), no recoge las rentas exentas ni la economía sumergida y usa la mediana nacional, mientras que el IMV usa umbrales propios por tipo de hogar.
- El Atlas de un año se publica con más de un año de retraso, así que el cálculo va por detrás de la nómina.
- En País Vasco y Navarra el IMV lo gestionan sus servicios forales y conviven con rentas autonómicas potentes (RGI, renta garantizada), así que el IMV solo cuenta una parte de la protección.
Sirve para comparar provincias entre sí, no para afirmar qué porcentaje de pobres cobra el IMV.

## 3. Beneficiarios de prestaciones por desempleo por cada 100 parados registrados (`proteccion_desempleo_territorio.beneficiarios_por_100_parados`)

**Pregunta.** ¿Cuántas personas cobran una prestación por desempleo por cada 100 parados registrados, en cada provincia?

**Fórmula.**

    beneficiarios_por_100_parados = beneficiarios de prestaciones por desempleo (PRD-7, mes m)
                                    / paro registrado del SEPE (mes m) × 100

Para diciembre de cada año desde 2015 y para el último mes publicado, cuando ya hay paro registrado de ese mes en `mercado_paro_registrado`.

**Contraste con la cifra oficial.** El Ministerio publica la **tasa de cobertura** solo para España: beneficiarios entre parados registrados con empleo anterior más los beneficiarios del subsidio agrario. En 2025 la oficial (media anual) fue del 78,1 %; la propia en diciembre de 2025 da 74 por cada 100 parados. La propia sale más baja porque el denominador incluye a quien busca su primer empleo.

**Limitaciones.**
- El numerador incluye a los beneficiarios del subsidio y la renta agraria de Andalucía y Extremadura, que en buena parte no están inscritos como parados: por eso esas provincias superan a veces los 100.
- Los fijos discontinuos que cobran la prestación en temporada baja no cuentan como parados registrados: en diciembre las provincias turísticas se disparan (Illes Balears, 270 por cada 100 parados en diciembre de 2025; Girona, 110).
- Los beneficiarios y el paro registrado son fotos de fin de mes de fuentes distintas (prestaciones y demandantes del SEPE).
- Desde noviembre de 2024 los datos de subsidios son provisionales por la reforma del nivel asistencial (Real Decreto-ley 2/2024).
