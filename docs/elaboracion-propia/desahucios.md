# Riesgo de desahucio por alquiler y plazas para personas sin hogar

**Elaboración propia.** Ningún organismo publica cuántos desahucios por alquiler hay por cada hogar que vive de alquiler, ni cuántas plazas de alojamiento hay por cada persona sin hogar. SpainFacts cruza fuentes oficiales del CGPJ y del INE. Página: `/vivienda/desahucios-y-sin-hogar`, secciones «¿Dónde es más probable un desahucio por alquiler?» y «¿Hay plazas para todos?».

Código: `ingestion/desahucios.py` (descargas), `transform/models/marts/desahucios_lanzamientos_anual.sql` (riesgo por alquiler) y `desahucios_centros.sql` (plazas y gasto).

## 1. Desahucios por alquiler por cada 1.000 hogares en alquiler

Para cada territorio (España, comunidad, provincia) y año *t*:

`lau_por_1000_hogares_alquiler(t) = 1000 × L_LAU(t) / H_alq(2021)`

- `L_LAU(t)`: lanzamientos practicados derivados de la Ley de Arrendamientos Urbanos (CGPJ, «Efecto de la crisis en los órganos judiciales»; juzgados de primera instancia y de primera instancia e instrucción). España: suma de los cuatro trimestres del año (serie desde 2013). Comunidades: hoja por Tribunal Superior de Justicia de los libros anuales (desde 2020). Provincias: hoja provincial de los libros anuales (desde 2021).
- `H_alq(2021)`: hogares (viviendas principales) en régimen de alquiler del INE, Censo de Población y Viviendas 2021, a 1 de enero de 2021 (mart `parquevivienda_censo`, variable «Régimen de tenencia», categoría «Alquiler»). Denominador fijo para todos los años.

Limitaciones:

- El denominador es de 2021. Si el número de hogares en alquiler ha crecido desde entonces (la tendencia de la última década), el indicador de los años posteriores está algo sobrestimado y el de los anteriores, subestimado.
- Los lanzamientos por la LAU incluyen locales comerciales y otros inmuebles arrendados, no solo viviendas; el CGPJ no los separa.
- El TSJ de Andalucía incluye Ceuta y Melilla: en la fila de Andalucía se suman la población y los hogares de las tres.
- En provincias pequeñas un año puede ser alto por azar: la página muestra también la media de los años disponibles.
- Los trimestres de 2026 muestran un cambio brusco del reparto por causa (menos LAU y más «otros») que coincide con la implantación de los tribunales de instancia (LO 1/2025); el año en curso va marcado como incompleto y no se usa para las cifras de la prosa.

Indicadores de apoyo en la misma tabla: `lanzamientos_por_100k_hab` (población del padrón a 1 de enero, mart `poblacion_territorios`; años posteriores al último padrón usan el último) y `lanzamientos_por_1000_hogares` (viviendas principales de la estimación del parque del Ministerio de Vivienda, mart `parquevivienda_parque`).

## 2. Plazas de alojamiento por cada 100 personas sin hogar

`plazas_por_100_sin_hogar = 100 × P(2022) / S(2022)`

- `P(2022)`: número medio de plazas de alojamiento existentes en 2022 (INE, Encuesta de centros y servicios de atención a personas sin hogar 2022, tabla 59743).
- `S(2022)`: personas sin hogar estimadas en 2022 (INE, Encuesta a las personas sin hogar 2022, tabla 54265).

Solo se calcula para 2022, el único año con las dos encuestas. Limitaciones: la encuesta de personas cubre solo a usuarios de centros y comedores en municipios de más de 20.000 habitantes, mientras que la de centros cubre todos los centros; una ratio por encima de 100 no significa que sobren plazas (hay plazas para colectivos concretos, como mujeres víctimas de violencia o personas migrantes, y personas que no las usan). Por eso la ratio es orientativa.

## 3. Gasto total de los centros

`gasto_meur = gasto medio por centro × número de centros / 10^6`

El INE publica el gasto medio por centro (tablas 32413, 49495, 59739 y 75678) y el número de centros que respondieron (32412, 49494, 59738 y 75677), pero no el total. El producto es una estimación. Se pasa a euros constantes con el deflactor de la casa (IPC del INE, mart `deflactor`) y se divide por la población para dar euros por habitante.

La edición de 2024 amplió el ámbito a los centros «de atención a personas sin hogar y en exclusión residencial»: sus plazas y su gasto no son comparables con 2018-2022.
