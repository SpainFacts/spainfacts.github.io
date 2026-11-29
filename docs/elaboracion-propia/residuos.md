# Residuos y agua: años de retraso frente a los objetivos y agua perdida en hogares equivalentes

**Elaboración propia.** Ningún organismo publica en cuántos años llegaría cada país (o cada comunidad) a los objetivos europeos de reciclaje y vertido a su ritmo actual, ni traduce las fugas de la red de agua a una magnitud doméstica. SpainFacts lo calcula con datos oficiales de Eurostat y del INE. Se usa en la página [Residuos, reciclaje y agua](/energia-clima/residuos-y-agua).

Código: `ingestion/residuos.py` (descarga) y `transform/models/marts/residuos_retraso_paises.sql`, `residuos_retraso_ccaa.sql` y `residuos_agua_ccaa.sql` (cálculo).

## 1. Años de retraso de cada país respecto a los objetivos de residuos municipales

**Tabla:** `residuos_retraso_paises` (una fila por país).

**Datos de partida:** Eurostat `env_wasmun` (residuos municipales generados y tratados, en miles de toneladas). Tasa de reciclaje = (reciclaje de materiales + compostaje y digestión) / generados × 100, igual que el indicador oficial `sdg_11_60`. Vertido = depósito en vertedero y otras eliminaciones (D1-D7, D12) / generados × 100. Las dos están en `residuos_municipales_paises`.

**Objetivos** (seed `residuos_objetivos_municipales`): preparación para la reutilización y reciclado del 55 % en 2025, 60 % en 2030 y 65 % en 2035 (Directiva (UE) 2018/851; Ley 7/2022, art. 26); vertido de como máximo el 10 % de lo generado en 2035 (Directiva (UE) 2018/850; Real Decreto 646/2020).

**Método:**

1. Ventana: los diez últimos años naturales hasta el último año con tasa de reciclaje del país (`anio_ultimo - 9` a `anio_ultimo`). Se exigen al menos seis años con dato.
2. Recta de mínimos cuadrados de la tasa sobre el año (`regr_slope`, `regr_intercept` de DuckDB): pendiente `p` (puntos porcentuales por año) y valor de la recta en el último año `v`.
3. Año de cruce de un objetivo `O`: `anio_ultimo + (O − v) / p`, redondeado hacia arriba y nunca anterior a `anio_ultimo + 1`. Si la tasa del último año ya supera el objetivo, el año de cruce es `anio_ultimo`. Si la pendiente no va en la buena dirección (≤ 0 para el reciclaje, ≥ 0 para el vertido) no hay año de cruce (`Sin tendencia al alza`). Los cruces posteriores a 2100 se dejan nulos (`Llegaría después de 2100`).
4. Años de retraso = año de cruce − año del objetivo (2025 para el 55 %, 2030 para el 60 %, 2035 para el vertido del 10 %). Cero o negativo: lo alcanzaría a tiempo.

**Limitaciones:**

- Es una **aproximación** de ritmo, no una previsión. Las tasas no evolucionan en línea recta: dependen de inversiones en plantas, de la recogida separada obligatoria de biorresiduos (Ley 7/2022: desde mediados de 2022 en municipios de más de 5.000 habitantes y desde 2024 en el resto), del impuesto al vertido (desde 2023) y de cambios de método.
- La Directiva 2018/851 cambió en 2020 el punto de medida (lo que entra en el reciclaje final, no lo recogido). Algunos países tienen rupturas de serie dentro de la ventana; no se corrigen.
- El objetivo legal es de «preparación para la reutilización y reciclado»; Eurostat da por separado la preparación para la reutilización (`PRP_REU`), casi nula en la mayoría de países, y no se suma.
- La UE-27 se trata como un país más, con su propia tendencia.

## 2. Ritmo de la recogida separada de cada comunidad

**Tabla:** `residuos_retraso_ccaa` (una fila por comunidad y España).

**Por qué no es la tasa de reciclaje:** el INE publica por comunidad las toneladas **recogidas** por tipo (tabla 67547), pero no lo que se recicla. La tasa de reciclaje oficial solo existe para España. Como indicador del ritmo de cada comunidad se usa la **recogida separada** en % del total recogido (sin residuos de construcción y demolición ni «otros», como el INE).

**Método:** el mismo de la sección 1 con la recogida separada, ventana de diez años hasta el último año (2024) y referencia del 55 %. Además se da la cuota de hace diez años (`separada_pct_hace_10`).

**Limitaciones:**

- El 55 % es una **referencia**, no una obligación de cada comunidad. Recogida separada y reciclaje no son lo mismo: parte de los residuos mezclados se recupera en plantas de tratamiento mecánico-biológico (en España, la tasa de reciclaje de Eurostat, 42,5 % en 2024, supera la recogida separada del INE, 27 %) y parte de lo recogido por separado son impropios que acaban en vertedero.
- Sin Ceuta ni Melilla (el INE no las publica).
- Kilos por habitante con el padrón a 1 de enero; el INE usa la población a 1 de julio, por lo que sus cifras difieren en unos pocos kilos.

## 3. Agua perdida en fugas: litros por habitante y hogares equivalentes

**Tabla:** `residuos_agua_ccaa`, columna `hogares_equivalentes_perdidas`.

**Datos de partida:** INE, Estadística sobre el suministro y saneamiento del agua: pérdidas reales en miles de m³ (tabla 53447) y en litros por habitante y día (tabla 53454, la publica el INE), y agua distribuida a los hogares en litros por habitante y día (tabla 53454). Tamaño medio del hogar a 1 de enero: INE, Estadística Continua de Población (`demografia_hogares`, desde 2021).

**Fórmula:**

```
hogares_equivalentes = pérdidas reales en litros (miles de m³ × 1.000.000) / (litros por habitante y día de los hogares × 365 × tamaño medio del hogar)
```

Es el número de hogares medios de la comunidad cuyo consumo de un año igualaría el agua que se pierde por fugas y roturas de la red ese año. Se redondea a centenas.

**Limitaciones:**

- Solo para los años con tamaño medio del hogar (2021 en adelante; la encuesta del agua es bienal desde 2020, así que 2022 y 2024).
- Pérdidas reales (fugas) solamente; las aparentes (contadores, fraudes, consumos no medidos) no son agua que se pierda físicamente y no se cuentan.
- Las pérdidas las estiman las propias entidades gestoras; el INE advierte de que dependen de la calidad de su medición.
- Ceuta y Melilla van juntas en las tablas del INE y no se incluyen.

## 4. Coste del agua en euros constantes

No es un indicador nuevo, pero se recalcula: el coste unitario del INE (€/m³ corrientes) se multiplica por el factor del IPC de `mother.deflactor` (`real = nominal × factor`, euros del último año completo, columna `anio_base`).
