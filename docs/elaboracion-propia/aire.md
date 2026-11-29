# Calidad del aire: población expuesta y años de retraso respecto a 2030

**Elaboración propia.** Ningún organismo publica, año a año, cuánta población española vive en municipios cuyas estaciones superan los límites que la UE aplicará en 2030 o las guías de la OMS, ni a qué ritmo se acerca cada ciudad a esos límites. SpainFacts lo calcula con las estadísticas anuales por estación que publica la Agencia Europea de Medio Ambiente (EEA) y el padrón del INE. Página: `/energia-clima/calidad-del-aire`.

Todo el cálculo es código abierto y se puede repetir: ingesta en `ingestion/aire.py`, modelos en `transform/models/staging/stg_aire_*.sql` y `transform/models/marts/aire_*.sql`, umbrales en el seed `transform/seeds/aire_umbrales.csv`.

## Datos de partida

- **Estadísticas anuales por estación** (`stg_aire_mediciones`): EEA, AQ e-Reporting (2015 en adelante; servicio `AQ_Statistics_WM`) y AirBase (hasta 2014). Media anual de NO₂, PM10 y PM2,5; días con máximo octohorario de ozono por encima de 120 µg/m³, de media en tres años.
  - Solo cuentan los años con **al menos el 75 % de datos válidos** (el criterio que usa la EEA en sus estadísticas anuales).
  - Si una estación tiene varios puntos de muestreo o la misma medida aparece repetida por régimen de evaluación, se queda el valor con más cobertura.
  - AirBase solo se usa para años sin e-Reporting.
  - **La EEA no tiene datos de España de 2020**: ese año falta en todas las series.
  - El año en curso queda fuera porque está incompleto.
- **Municipio de cada estación** (`stg_aire_estaciones`): el código nacional de la estación tiene 8 cifras (provincia, municipio y número de estación), y sus 5 primeras son el código INE del municipio. Se acepta solo si el municipio existe en el padrón. Unas 50 de las ~940 estaciones no lo traen y quedan sin municipio, así que no cuentan en los indicadores por municipio, aunque sí en los de estaciones.
- **Población**: padrón municipal del INE (`poblacion_municipios`) y población de España (`poblacion_territorios`) del mismo año. Si no hay padrón de ese año, se usa el anterior más cercano (1996 para los años anteriores a 1996).
- **Umbrales** (`aire_umbrales`):

| Contaminante | Límite vigente | Límite UE 2030 | Guía OMS 2021 |
|---|---|---|---|
| NO₂ (media anual) | 40 µg/m³ | 20 µg/m³ | 10 µg/m³ |
| PM10 (media anual) | 40 µg/m³ | 20 µg/m³ | 15 µg/m³ |
| PM2,5 (media anual) | 25 µg/m³ | 10 µg/m³ | 5 µg/m³ |
| O₃ (días > 120 µg/m³, media de 3 años) | 25 días | 18 días | no evaluable con estos datos |

Una estación **supera** un umbral si su valor es estrictamente mayor que él.

## 1. Población en municipios con alguna estación por encima de cada umbral (`aire_umbral_poblacion`)

Para cada año, contaminante y umbral:

- `n_estaciones_sobre` / `n_estaciones`: estaciones con dato válido que superan el umbral.
- Un municipio está **por encima** si al menos una de sus estaciones supera el umbral.
- `poblacion_sobre` = suma de la población de esos municipios.
- `poblacion_sobre_pct` = `poblacion_sobre` / población de España × 100.
- `poblacion_cubierta` (y `_pct`) = población de todos los municipios con alguna estación de ese contaminante. Sirve para ver qué parte del país se mide.

**Limitaciones.**

- Es una **cota de exposición**, no una exposición medida. Las estaciones de tráfico se sitúan donde la contaminación es mayor, así que no todo el municipio respira lo que marca su peor estación. Aun así, el límite legal se aplica en cada punto de medida, y la cifra dice cuánta gente vive donde la ley (o la OMS) no se cumple en algún punto.
- Los municipios sin estación no cuentan, aunque su aire supere los umbrales (por ejemplo, el ozono en zonas rurales o las coronas metropolitanas sin red propia). La cifra infravalora la exposición fuera de las ciudades.
- La red cambia: cada año hay más estaciones de PM2,5, y una estación nueva en un municipio grande puede subir la serie sin que el aire haya empeorado. Por eso la página da también `poblacion_cubierta_pct`.
- Para medir la exposición del conjunto de la población, la EEA publica la concentración media ponderada por población, que sale de sus mapas que combinan estaciones y modelos. Está en `aire_salud_paises` y `aire_salud_provincias` y es la que se usa para comparar países.

## 2. Años de retraso de cada ciudad respecto al límite de 2030 (`aire_ciudades_retraso`)

Para cada municipio que sigue midiendo NO₂ o PM2,5 (con dato en el último o en el penúltimo año):

1. Serie anual de su **peor estación** (`aire_municipios.max_ugm3`), porque el límite se cumple o no estación por estación.
2. Ventana de los **últimos diez años** hasta el último año con dato. Hacen falta al menos **6 años con dato**; si no, la situación es «Sin serie suficiente».
3. **Recta de mínimos cuadrados** del valor sobre el año (`regr_slope`, `regr_intercept`): `pendiente_anual`, en µg/m³ por año.
4. Año en que la recta baja del límite de 2030 (NO₂ 20, PM2,5 10 µg/m³):
   `anio_cumple = ceil((límite − ordenada) / pendiente)`, y nunca antes del año siguiente al último dato.
   - Si el último valor ya está por debajo del límite: «Ya cumple» y `anio_cumple` = último año.
   - Si la pendiente baja menos de 0,1 µg/m³ al año (o sube): «Sin tendencia a la baja», sin año. Proyectar una recta casi plana daría fechas a decenios vista sin sentido.
5. `retraso_anios = anio_cumple − 2030`. Si es positivo, la ciudad «Llegaría tarde»; si es cero o negativo, «Cumpliría a tiempo».

**Limitaciones.**

- Es una **aproximación lineal**. Las concentraciones dependen del tiempo de cada año (lluvia, viento, episodios de polvo sahariano) y de las medidas que se tomen: zonas de bajas emisiones, renovación de los coches, cierres de centrales. Una recta no prevé nada de eso, así que el resultado indica el ritmo de los últimos años y no es una previsión.
- La peor estación puede cambiar de un año a otro, y las estaciones abren y cierran. Una estación nueva más expuesta puede romper la tendencia.
- La serie tiene el hueco de 2020 (la EEA no tiene datos de España de ese año). Además, la caída de la movilidad en 2020-2021 baja algunos valores y puede inclinar la recta.
- La Directiva (UE) 2024/2881 permite aplazar el cumplimiento hasta 2035 o 2040 en algunas condiciones. Aquí se mide frente a 2030, sin aplazamientos.

## Comprobaciones

- Las tablas no tienen claves repetidas (`transform/tests/aire_claves_unicas.sql`), y los modelos y pruebas de dbt pasan.
- Las 508 estaciones de NO₂ con dato válido en 2025 tienen municipio asignado.
- La serie de la peor estación de tráfico de Madrid y Barcelona reproduce el incumplimiento conocido del límite vigente de NO₂ (40 µg/m³): Madrid lo superó hasta 2021 y Barcelona hasta 2022. Ese incumplimiento motivó la sentencia del Tribunal de Justicia de la UE de 22 de diciembre de 2022 (asunto C-125/20).
- Pendiente: cotejar el número de estaciones por año con el visor de estadísticas de la EEA.
