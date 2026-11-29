# Descomposición de la brecha de PIB por habitante (España frente a Europa y comunidades frente a España)

**Elaboración propia.** Eurostat publica el PIB por habitante en paridad de poder de compra (PPS) y, por separado, la productividad por hora, las horas por ocupado y el empleo. Ningún organismo publica, año a año, cuánto de la distancia de España con la UE-27 (o con Alemania, Francia, Italia y Portugal) se debe a cada una de esas piezas, ni lo mismo para cada comunidad autónoma frente a la media española. SpainFacts lo calcula con datos oficiales y una identidad contable exacta.

Página: [/economia/productividad](https://spainfacts.org/economia/productividad). Código: `ingestion/productividad.py`, `transform/models/marts/productividad_brecha.sql` y `productividad_brecha_ccaa.sql` (sobre `productividad_paises` y `productividad_ccaa`).

## Identidad

Para cada país o comunidad y año:

```
PIB/hab = (PIB / horas) × (horas / ocupados) × (ocupados / población 15-64) × (población 15-64 / población)
           f1: productividad   f2: horas por     f3: tasa de empleo          f4: peso de la población
               por hora            ocupado           (15-64)                     en edad de trabajar
```

Es una identidad: los términos intermedios se cancelan y el producto da el PIB por habitante.

## Fórmula de la contribución (diferencias logarítmicas)

Con `r_i = f_i(España) / f_i(referencia)` y `R = Π r_i = PIB/hab(España) / PIB/hab(referencia)`:

- **Brecha total** (`brecha_pct`) = 100 · (R − 1). Negativa si España está por debajo.
- **Puntos logarítmicos** (`log_puntos`) = 100 · ln(r_i). Suman exactamente 100 · ln(R).
- **Contribución en puntos porcentuales** (`contribucion_pp`) = 100 · (R − 1) · ln(r_i) / ln(R).

La contribución reparte la brecha total entre los cuatro factores en proporción a su diferencia logarítmica, de modo que **las cuatro contribuciones suman exactamente la brecha en %**. El factor de escala (R − 1) / ln(R) tiende a 1 cuando la brecha es pequeña, así que no se dispara cerca de cero; si ln(R) = 0 se usa `log_puntos`. Las diferencias logarítmicas no dependen del orden en que se pongan los factores (a diferencia de una descomposición por sustituciones sucesivas).

## Datos de cada factor

**España frente a la UE-27 y países (1995-último año, `productividad_brecha`):**

| Factor | Dato (Eurostat) |
|---|---|
| f1 PIB por hora en PPS | `nama_10_lp_ulc`, NLPR_HW, CP_MPPS_EU27_2020 |
| f2 Horas por ocupado | `nama_10_lp_ulc`, HW_EMP |
| f3 · f4 Ocupados por habitante | `nama_10_lp_ulc`, EMP_HAB (ocupados de contabilidad nacional, concepto interior) |
| f4 Peso de 15-64 | `demo_pjanind`: 100 − PC_Y0_14 − PC_Y65_MAX (1 de enero) |
| f3 Tasa de empleo | EMP_HAB / f4 |

El PIB por habitante que resulta (f1 · f2 · EMP_HAB) coincide con el publicado en `nama_10_pc` salvo redondeos: la columna `brecha_oficial_pct` lo deja a la vista (diferencias de 0,2-0,4 puntos con la UE-27, Alemania, Francia e Italia, y de hasta 0,8 con Portugal).

**Comunidades frente a España (2000-último año, `productividad_brecha_ccaa`):** PIB en millones de PPS (`nama_10r_2gdp`), horas trabajadas (`nama_10r_2emhrw`), ocupados (`nama_10r_3empers`), población media (`nama_10r_3popgdp`) y población a 1 de enero total y de 15 a 64 años (`demo_r_pjanaggr3`). La referencia es la fila de España (geo `ES`) de las mismas tablas regionales.

## Cruce por tamaño de empresa

En la sección de tamaño de empresa, la página calcula también la productividad aparente que tendría España **con el reparto del empleo por tamaños de Alemania** y la productividad española de cada tamaño (Eurostat `sbs_sc_ovw`, economía de mercado no financiera):

```
P(España con estructura alemana) = Σ_tamaño  productividad_ES(tamaño) × peso_empleo_DE(tamaño)
parte de la distancia por estructura = [P(ES con estructura DE) − P(ES)] / [P(DE) − P(ES)]
```

El resto de la distancia se debe a que cada tamaño es menos productivo en España. Es un cálculo estático (no supone que las empresas españolas, al crecer, alcanzarían la productividad de las alemanas de ese tamaño).

## Limitaciones

- **PPS de un año.** Los niveles en PPS sirven para comparar países en un mismo año, no para medir el crecimiento de un país en el tiempo (las paridades se revisan y cambian de cesta). Por eso la brecha se calcula año a año y la evolución de la productividad se mira aparte, en volumen.
- **Tasa de empleo de contabilidad nacional.** Divide los ocupados de cualquier edad, incluidos no residentes que trabajan en el país, entre la población residente de 15 a 64 años. Es más alta que la tasa de empleo de la EPA y en Luxemburgo supera el 100 % por los trabajadores transfronterizos. Para España la diferencia con la EPA viene sobre todo de los ocupados de 65 o más años y del concepto de ocupado (puestos equivalentes de la contabilidad nacional).
- **Desplazamientos entre comunidades.** En las cuentas regionales los ocupados se cuentan por lugar de trabajo y la población por residencia. Madrid tiene una tasa de empleo inflada (y Castilla-La Mancha y Castilla y León, rebajada) por quienes viven en una comunidad y trabajan en otra. Lo mismo afecta al PIB por habitante publicado por Eurostat y el INE.
- **Población a 1 de enero.** El peso de 15-64 años se toma a 1 de enero; los ocupados y el PIB son medias del año. El efecto es de décimas.
- **PIB, no renta.** El PIB por habitante mide la producción en el territorio. En Irlanda y Luxemburgo está inflado por las multinacionales y los trabajadores transfronterizos; por eso la página no los usa como referencia en la descomposición.
- **Factores no independientes.** La descomposición es contable, no causal: una caída del empleo poco productivo sube la productividad media por hora (efecto composición, visible en España entre 2008 y 2013).
- **UE-27 antes de 2000.** Eurostat no da el peso de la población de 15 a 64 años de la UE-27 antes de 2001, así que la descomposición frente a la UE-27 empieza en 2001 (frente a los países, en 1995).
