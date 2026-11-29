# Defensa: indicadores de elaboración propia

**Elaboración propia.** La página [Defensa](/cuentas-publicas/defensa) usa datos oficiales de la OTAN, Eurostat, el Banco Mundial (SIPRI), la Intervención General de la Administración del Estado (IGAE, en el BOE) y la Secretaría de Estado de Comercio, y calcula cuatro indicadores que ningún organismo publica tal cual. Todo el cálculo está en los modelos `transform/models/marts/defensa_*.sql` (ingesta en `ingestion/defensa.py` y `ingestion/defensa_boe.py`).

## 1. Presupuesto inicial de Defensa frente a lo gastado

`defensa_presupuesto`: `desviacion_meur`, `desviacion_pct`, `desviacion_meur_real`, `credito_inicial_eur_hab_real`, `obligaciones_eur_hab_real`.

- **Fórmula:** desviación = obligaciones reconocidas netas − créditos iniciales de la Sección 14 «Defensa» del Presupuesto del Estado; en % = 100 × (obligaciones / créditos iniciales − 1).
- **Fuente:** resolución de la IGAE con las «Operaciones de ejecución del Presupuesto del Estado y de sus modificaciones y operaciones de Tesorería» del mes de diciembre, publicada en el BOE entre marzo y abril del año siguiente (artículo 136 de la Ley General Presupuestaria). Se leen dos estados: «Estado de ejecución. Secciones» y «Modificaciones de crédito por secciones». La resolución de diciembre es el cierre del ejercicio que publica la IGAE en el BOE; la liquidación definitiva de la Cuenta General del Estado puede diferir en importes pequeños.
- **Desglose de la diferencia:** las modificaciones de crédito por tipo: ampliaciones de crédito (créditos ampliables, sobre todo los de las operaciones de mantenimiento de la paz y misiones en el exterior), créditos extraordinarios y suplementos de crédito (con ellos se pagan en buena parte los Programas Especiales de Modernización, PEM), transferencias netas con otras secciones, incorporaciones de remanentes del año anterior, créditos generados por ingresos y bajas por anulación. La suma de las modificaciones es la diferencia entre el crédito definitivo y el inicial; la desviación entre obligaciones y crédito inicial es esa suma menos lo que quedó sin gastar (remanentes).
- **Euros constantes y por habitante:** × factor de `deflactor` (IPC del INE, media anual) y / padrón del INE a 1 de enero.
- **Por qué importa:** en los años de presupuesto prorrogado (2024 y 2025 repiten los créditos iniciales de 2023), todo el aumento del gasto en defensa se hace con modificaciones aprobadas por el Gobierno durante el año, y no aparece en la cifra del presupuesto aprobado.
- **Limitaciones:** faltan 2017 y 2020 (los PDF del BOE de esos años tienen las tablas como imagen). Solo cuenta la Sección 14; parte del gasto en defensa está en otras secciones (ver el punto 2). Las obligaciones de un año pueden incluir pagos de programas de armamento de años anteriores.

## 2. Gasto en defensa fuera del presupuesto del Ministerio

`defensa_presupuesto.otros_gastos_otan_meur` (y `_real`) = gasto en defensa que España declara a la OTAN (Tabla 1 de «Defence Expenditure of NATO Countries», millones de euros corrientes) − obligaciones reconocidas de la Sección 14.

- Es lo que el Gobierno cuenta como gasto en defensa ante la OTAN y no pasa por el presupuesto del Ministerio de Defensa: pensiones militares (Clases Pasivas), programas de armamento prefinanciados por el Ministerio de Industria, organismos autónomos de Defensa, aportaciones a la OTAN y otros gastos incluidos en la declaración.
- **Limitaciones:** la OTAN no publica el desglose por sección presupuestaria, así que el indicador es una diferencia, no una suma de partidas identificadas. La serie de la OTAN se revisa en cada edición (se usa la última) y los dos últimos años son estimaciones.

## 3. Lo que le falta (o sobra) a España para el 2 % del PIB

`defensa_espana_objetivo`: `brecha_2pct_meur`, `brecha_2pct_meur_real`, `brecha_2pct_eur_hab_real`, y lo mismo para el 3,5 % de La Haya (`brecha_3_5pct_*`).

- **Fórmula:** PIB implícito = gasto declarado a la OTAN (millones de €) / (gasto en % del PIB / 100); brecha = (objetivo − gasto en % del PIB) / 100 × PIB implícito. Positivo: lo que faltaría para llegar al objetivo; negativo: lo que se gasta por encima. En euros constantes con `deflactor` y por habitante con el padrón del INE (el último año sin padrón usa el último disponible).
- **Objetivos:** seed `defensa_objetivos` (2 % del PIB y 20 % en equipamiento, Cumbre de Gales de 2014; 3,5 % de gasto básico en 2035, Cumbre de La Haya de 2025).
- **Limitaciones:** la OTAN calcula el % sobre el PIB real a precios de 2021, no sobre el PIB nominal; el PIB implícito es por tanto aproximado (la diferencia con el PIB nominal del INE es pequeña porque la OTAN reescala las series, pero no nula). Los dos últimos años son estimaciones de la OTAN.

## 4. Gasto en equipamiento, personal y operaciones por habitante

`defensa_espana_objetivo`: `equipo_eur_hab_real`, `personal_eur_hab_real`, `infraestructura_eur_hab_real`, `otros_eur_hab_real` = gasto por habitante en euros constantes × reparto de la OTAN (Tablas 8a y 8b) / 100; y `brecha_equipo_20pct_meur_real` = (20 − % en equipamiento) / 100 × gasto en euros constantes.

- El reparto es el que publica la OTAN: equipamiento principal e I+D asociada; personal militar y civil con pensiones; infraestructura (incluida la común de la OTAN); otros (operaciones y mantenimiento, otra I+D).

## Otras transformaciones

- **Militares por 1.000 habitantes** (`defensa_gasto_paises.militares_por_1000_hab`): efectivos de la Tabla 7 de la OTAN / población deducida de la propia OTAN (PIB real / PIB real por habitante), para que todos los aliados usen la misma fuente. En `defensa_espana_objetivo` se usa el padrón del INE.
- **Puesto entre los aliados** (`defensa_gasto_paises.puesto_pib`): clasificación por gasto en % del PIB entre los aliados que ya eran miembros ese año (Finlandia desde 2023, Suecia desde 2024, Macedonia del Norte desde 2020, Montenegro desde 2017).
- **Exportaciones de material de defensa en euros constantes y por habitante** (`defensa_exportaciones_anual`): euros corrientes del informe de Comercio × `deflactor`, / padrón. Cuota de los destinos de la UE y de la OTAN con `paises_iso` y el seed `defensa_otan_paises` (miembros de la OTAN en cada año). Son exportaciones realizadas (envíos), no autorizaciones.
