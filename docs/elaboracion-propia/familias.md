# Familias: divorcios por cada 100 bodas, probabilidad de divorcio y calendario familiar

**Elaboración propia.** El INE publica por separado los matrimonios, los divorcios y las edades medias de cada hito de la vida familiar. SpainFacts los cruza en tres indicadores que ningún organismo publica tal cual para España y sus comunidades. Página: `/demografia/familias`. Modelos: `transform/models/marts/familias_rupturas.sql` y `familias_calendario.sql`.

## 1. Divorcios por cada 100 matrimonios (`familias_rupturas.divorcios_por_100_matrimonios`)

**Fórmula.** Divorcios del año ÷ matrimonios del mismo año × 100.

- Divorcios: Estadística de Nulidades, Separaciones y Divorcios (ENSD, INE, tabla 20171), por comunidad del juzgado o notaría que resuelve.
- Matrimonios: Movimiento Natural de la Población (tablas 6529 + 9109 + 9110), por residencia de los cónyuges.
- En provincias (la página no carga el número de divorcios por provincia) se usa el cociente de las dos tasas brutas (divorcios por 1.000 habitantes ÷ matrimonios por 1.000 habitantes), que comparten la misma población.

**Límites.**
- No es la proporción de matrimonios que se rompen: los divorcios de un año vienen de matrimonios celebrados en años muy distintos. Si las bodas caen (2020, por la pandemia), el cociente sube aunque nadie se divorcie más.
- La ENSD sale antes que los matrimonios del MNP: el último año de divorcios queda sin cociente hasta que se publican las bodas.
- Eurostat publica el mismo cociente para España y los demás países (`DIVMARPCT`); la página usa el de Eurostat para comparar con Europa y el propio para las comunidades.

## 2. Probabilidad aproximada de que un matrimonio acabe en divorcio (`familias_rupturas.divorcio_probabilidad_pct`)

**Fórmula.** Indicador coyuntural de divorcialidad ÷ indicador coyuntural de nupcialidad × 100.

- Indicador coyuntural de divorcialidad (INE, tabla 25210): número medio de divorcios por persona a lo largo de su vida si se mantuvieran las tasas de divorcio por edad del año.
- Indicador coyuntural de nupcialidad (INE, tabla 1457): número medio de matrimonios (primeros y siguientes) por persona con las tasas por edad del año.
- Ambos, ambos sexos y todas las nacionalidades. Desde 2005 (la ENSD empieza ese año).

**Lectura.** Si con el comportamiento de un año cada persona se casara de media 0,55 veces y se divorciara 0,24 veces, unos 44 de cada 100 matrimonios acabarían en divorcio.

**Límites.**
- Es una medida transversal (de un año), no el seguimiento de una generación real. Si la gente retrasa las bodas, el indicador de nupcialidad baja y la «probabilidad» sube sin que cambie el riesgo real de divorcio.
- El cociente usa dos cifras que el INE redondea a dos decimales (por ejemplo 0,24 y 0,55), así que el resultado tiene un margen de unos ±2 puntos. En 2020 sale muy alto porque la pandemia hundió las bodas de ese año.
- No tiene en cuenta que el matrimonio también termina por viudedad, ni las separaciones y nulidades.
- Los divorcios incluyen los de segundas y siguientes nupcias; por eso el denominador es la nupcialidad total y no la de primeros matrimonios.

## 3. Calendario familiar (`familias_calendario`)

Una sola tabla por año con la edad media de tres hitos:

| Columna | Fuente | Desde |
|---|---|---|
| `edad_emancipacion` (y por sexo) | Eurostat `yth_demo_030`, edad media estimada a la que se deja el hogar de los padres | 2000 |
| `edad_primer_matrimonio_mujeres` / `_hombres` | INE, Indicadores Demográficos Básicos, tabla 1430 | 1976 |
| `edad_primer_hijo` | INE, edad media de la madre al primer hijo (tabla 1579, vía `demografia_anual`) | 1975 |

**Límites.** Son medias de personas distintas en cada hito (quienes se casan, quienes tienen un primer hijo), no la biografía de las mismas personas. La edad de emancipación de Eurostat es una estimación a partir de la Encuesta de Población Activa y no es comparable con la del INE. Desde 2005 la edad media de la madre al primer hijo es inferior a la de las mujeres al primer matrimonio: parte de los primeros hijos nace fuera del matrimonio (ver el porcentaje de nacidos de madre no casada).

## Reproducir

```bash
SPAINFACTS_DESTINO=local SPAINFACTS_DUCKDB=<ruta> python -c "from ingestion.destino import pipeline; from ingestion.familias import familias; pipeline('familias').run(familias())"
dbt build --select "stg_familias_ine stg_familias_eurostat familias_*"
```
