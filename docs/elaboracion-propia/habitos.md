# Hábitos y salud mental: gradiente social, abortos en centros públicos y tasa europea de aborto

**Elaboración propia.** Las encuestas de salud del INE publican el tabaco y la obesidad por nivel de estudios, pero no dicen cuánto más fuman o pesan quienes tienen menos estudios, ni cómo ha cambiado esa distancia. El Ministerio de Sanidad publica cuántos abortos hace cada tipo de centro en cada comunidad, pero no el porcentaje que se hace en la sanidad pública. Y Eurostat publica el número de abortos de cada país, pero no una tasa comparable con la del Ministerio. SpainFacts calcula las tres cifras para la página [Hábitos de vida, drogas y salud mental](/sociedad/habitos-y-salud-mental).

Todo el cálculo es código abierto y se puede repetir: ingesta en `ingestion/habitos.py`, modelos en `transform/models/staging/stg_habitos_ine.sql` y `transform/models/marts/habitos_*.sql`.

## 1. Gradiente social del tabaco y la obesidad

**Tabla:** `habitos_gradiente_social`, columnas `cociente_basico_superior` y `diferencia_pp`. Se basa en `habitos_factores_estudios`.

**Fuente:** INE, Encuesta Nacional de Salud (2011, 2017) y Encuesta Europea de Salud en España (2009, 2014, 2020, 2023). Tablas de fumadores y de índice de masa corporal por sexo, edad y nivel de estudios (números en miles de personas). Las rutas y los números de tabla de cada edición están en `TABLAS_INE` de `ingestion/habitos.py`.

**Grupos de estudios.** Desde 2014 el INE usa tres niveles. 2009 y 2011 tenían siete, y SpainFacts los agrupa así:

| Grupo | Niveles de 2009 y 2011 |
|---|---|
| Básico e inferior | Sin estudios o primarios incompletos, primarios completos, secundarios de 1.ª etapa |
| Intermedio | Secundarios de 2.ª etapa (bachillerato, FP de grado medio) |
| Superior | FP de grado superior o equivalente, universitarios |

Los porcentajes de cada grupo se recalculan sumando personas, no promediando porcentajes.

**Fórmula.** Para cada edición t, sexo s, edad e e indicador i (fumador diario u obesidad, IMC ≥ 30):

    pct(grupo) = 100 × personas con el hábito / (personas del grupo − «no consta»)
    cociente_basico_superior = pct(Básico e inferior) / pct(Superior)
    diferencia_pp = pct(Básico e inferior) − pct(Superior)

Un cociente de 1 significa que no hay diferencia social. Un cociente de 2 significa que el hábito es el doble de frecuente entre quienes tienen estudios básicos.

**Edad.** El cociente de toda la población mezcla generaciones. Los mayores tienen menos estudios y fuman menos, y eso rebaja el gradiente del tabaco. Por eso la página usa la edad de **25 a 64 años**, que el INE solo da desde 2011. La comparación europea usa la Encuesta Europea de Salud de Eurostat (`habitos_factores_ue`, ISCED 0-2 frente a 5-8). Allí, en la oleada de 2019, la franja disponible es de **15 a 64 años**, así que esa comparación no es idéntica a la serie española.

**Limitaciones.**
- Son encuestas. El peso y la talla los declara el entrevistado, y la obesidad suele salir algo por debajo de la medida.
- El grupo «Superior» de 2009 y 2011 se reconstruye a partir de niveles detallados. La frontera entre FP de grado medio y superior puede no coincidir exactamente con la de 2014 en adelante.
- La ENSE de 2006 no publica la tabla por estudios, así que la serie empieza en 2009 (2011 para 25-64).
- No se ajusta por edad dentro de la franja de 25 a 64 años. Parte de la diferencia puede deberse a la distinta edad media de cada grupo.

## 2. Abortos hechos en centros públicos por comunidad

**Tabla:** `habitos_ive_ccaa`, columnas `ive_centro_publico` y `centro_publico_pct`.

**Fuente:** Ministerio de Sanidad, *Interrupción voluntaria del embarazo. Datos definitivos* de 2023 y 2024 (PDF). Se usan las tablas por comunidad de residencia y tipo de centro (CA.2 / G.3) y, para España, la tabla EV.4 (porcentaje por tipo de centro, 2014-2024). Datos públicos del Ministerio, con reutilización libre citando la fuente.

**Fórmula.**

    ive_centro_publico = IVE en centros hospitalarios públicos + IVE en centros extrahospitalarios públicos
    centro_publico_pct = 100 × ive_centro_publico / IVE totales de la comunidad

En España antes de 2023, `centro_publico_pct` es la suma de los dos porcentajes públicos de la tabla EV.4.

**Reglas.**
- Cada PDF repite los años anteriores. Cuando dos PDF dan un mismo año, se usa el más reciente. Por ejemplo, el total de 2023 es 103.907 en el PDF de 2023 y 103.097 en el de 2024.
- La EV.4 del PDF de 2024 escribe el total de 2018 como «95,917». Todo total por debajo de 1.000 en esa tabla se multiplica por 1.000.
- La comunidad es la de residencia de la mujer, no la del centro. Una comunidad con 0 % puede derivar a sus residentes a clínicas privadas concertadas, y la financiación pública de esas intervenciones no se ve en esta cifra.

**Limitaciones.**
- El dato por comunidad solo existe para 2023 y 2024. Los PDF de 2015 a 2022 ya no están en la web del Ministerio (devuelven 404).
- La tasa por 1.000 mujeres de 15 a 44 años (tabla EV.2) es la del Ministerio. Ceuta y Melilla no tienen tasa propia.

## 3. Tasa europea de aborto por 1.000 mujeres de 15 a 44 años

**Tabla:** `habitos_ive_ue`, columna `ive_por_1000_mujeres_15_44`.

**Fuente:** Eurostat, `demo_fabort` (abortos legales, todas las edades) y `demo_pjangroup` (población a 1 de enero por sexo y grupo quinquenal). Licencia CC BY 4.0.

**Fórmula.**

    mujeres_15_44 = suma de las mujeres de 15-19, 20-24, 25-29, 30-34, 35-39 y 40-44 años
    ive_por_1000_mujeres_15_44 = 1.000 × abortos / mujeres_15_44

Solo se calcula cuando están los seis grupos de edad. Es el mismo denominador que usa el Ministerio, pero el numerador incluye los abortos de mujeres de cualquier edad. Por eso la tasa de España sale algo distinta de la oficial: 11,93 frente a 12,22 en 2023.

**Limitaciones.** Cada país registra los abortos a su manera. Algunos no incluyen los de clínicas privadas o los farmacológicos hechos fuera del hospital. La comparación es orientativa.
