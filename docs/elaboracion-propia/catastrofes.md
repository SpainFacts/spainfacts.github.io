# Catástrofes naturales: indicadores de elaboración propia

**Elaboración propia.** La página [/energia-clima/catastrofes-naturales](/energia-clima/catastrofes-naturales) usa cifras oficiales (INE, Eurostat, OMS, IGN) y calcula tres indicadores que ningún organismo publica tal cual. Ingesta en `ingestion/catastrofes.py`, modelos en `transform/models/marts/catastrofes_*.sql`.

## 1. Concentración del daño (`catastrofes_concentracion_paises`)

**Pregunta:** ¿qué parte de las pérdidas por fenómenos meteorológicos y climáticos de los últimos 45 años se concentra en unos pocos años?

**Fuente:** Eurostat `cli_iad_loss` (pérdidas totales, aseguradas o no, por tormentas, inundaciones, olas de calor y frío, sequías e incendios; datos de CATDAT/RiskLayer reunidos por la Agencia Europea de Medio Ambiente), valor anual, 1980-último año, por país.

**Cálculo, para cada país:**

- Euros constantes: Eurostat da las pérdidas a precios constantes de 2022. Se multiplican por el factor del año 2022 de `deflactor_paises` (IPCA del país: índice del año base / índice de 2022) para expresarlas en euros del último año completo. Por habitante: la columna `EUR_HAB_KP` de Eurostat con el mismo factor.
- `perdidas_meur_real` = suma de las pérdidas de todos los años.
- `pct_10_peores_anios` = 100 × (suma de los 10 años con más pérdidas) / (suma de todos los años).
- `peor_anio`, `pct_peor_anio` = año con más pérdidas y su porcentaje del total.
- `perdidas_eur_hab_real_media` = media simple de las pérdidas por habitante de todos los años; `_media_10a` la de los diez últimos años con dato; `_media_antes` la de los años anteriores.

**Limitaciones:**

- La serie depende de unos pocos episodios extremos: un solo año (en España, 2024, por la DANA de Valencia) mueve mucho las medias. Una media más alta en los últimos diez años no prueba por sí sola una tendencia.
- No incluye terremotos ni volcanes (no son fenómenos meteorológicos).
- Año base: los metadatos de Eurostat dicen «2022 constant prices»; si Eurostat cambia el año base sin actualizar los metadatos, los euros reales quedarían desviados unos puntos. Revisar en cada actualización.
- Las estimaciones de CATDAT para episodios recientes se revisan en las ediciones siguientes.

## 2. Muertes por fuerzas de la naturaleza comparadas entre países (página, sección «Comparación con Europa»)

**Fuente:** OMS, WHO Mortality Database (ficheros `morticd10`), causas CIE-10 X30-X39 («exposición a fuerzas de la naturaleza»), todas las edades y ambos sexos; población media de Eurostat (`poblacion_paises`).

**Cálculo:** tabla `catastrofes_fallecidos` (país × año × código CIE a 3 caracteres; los años con estadística de causas de muerte y sin ninguna muerte por un código valen 0). En la página, para 2013-2022: tasa = suma de muertes de esos años × 1.000.000 / suma de la población de esos años. Se separan «calor y frío» (X30, X31) del resto (inundación X38, tormenta X37, alud y desprendimiento X36, rayo X33, terremoto X34, volcán X35, otras X39, luz solar X32).

**Limitaciones:**

- Solo cuenta las muertes que el certificado de defunción atribuye directamente al fenómeno. El grueso de la mortalidad por calor (exceso de muertes por enfermedades agravadas) no está aquí.
- Cada país codifica de forma distinta las muertes por calor y frío (en los países bálticos, por ejemplo, hay muchas por frío excesivo ligadas a personas sin hogar o con alcohol), así que la comparación es orientativa.
- No todos los países tienen todos los años (Alemania hasta 2020; Portugal, Bélgica, Irlanda y Grecia hasta 2022). La tasa se calcula con los años disponibles.
- Para España, la OMS recoge los datos de la estadística de defunciones según la causa de muerte del INE, que en INEbase no publica el detalle por código CIE.

## 3. Sismicidad por provincia (`catastrofes_terremotos_provincia`)

**Fuente:** catálogo de terremotos del IGN, dos descargas: magnitud ≥ 4 desde 1900 e intensidad ≥ VI desde el año 1000, recuadro 26-45 N, 20 O-6 E.

**Cálculo:**

- Provincia del epicentro: el IGN termina la localización con la abreviatura de la provincia o de la isla («NE LORCA.MU», «W FRONTERA.IHI»). La tabla `catastrofes_ign_sufijos` (seed) traduce la abreviatura a código INE; las localizaciones históricas sin abreviatura que nombran una isla canaria o solo «Granada»/«Almería» se asignan a su provincia.
- Ámbito: «España» si se asigna provincia; «Mar próximo a España» si la localización es marítima y cercana (golfo de Cádiz, Alborán, Baleares, Canarias, Cantábrico, Galicia, Levante, estrecho...); «Otros países y mar abierto» el resto (sufijos ARG, MAC, POR, FRA y zonas como Azores-Cabo de San Vicente).
- Por provincia: número de terremotos de magnitud ≥ 4 desde 1900 y desde 1975, número con intensidad máxima ≥ VI desde el año 1000 («VIII-IX» cuenta como 8,5), y el mayor por magnitud y por intensidad.

**Limitaciones:**

- La provincia es la del municipio al que el IGN refiere el epicentro, que puede estar en el mar cerca de la costa.
- El catálogo es mucho más completo en las últimas décadas: los recuentos desde 1900 infravaloran la primera mitad del siglo XX y los históricos dependen de los documentos conservados.
- La magnitud mezcla escalas (mbLg, mb, Mw...) según la época y el tamaño del terremoto.
- Terremotos muy profundos (Dúrcal, Granada, 1954, a más de 600 km) tienen magnitud alta y casi ningún efecto en superficie.

## Lo que no se ha podido calcular

El encargo pedía el coste asegurado acumulado por provincia y habitante en los últimos 30 años y la tendencia de las indemnizaciones por inundación. Necesitan la «Estadística de Riesgos Extraordinarios» del Consorcio de Compensación de Seguros (por causa y provincia desde 1971), cuyo servidor prohíbe la descarga automática en su `robots.txt`. El INE solo difunde el total anual (serie ODS225, desde 2008), que es lo que usa la página.
