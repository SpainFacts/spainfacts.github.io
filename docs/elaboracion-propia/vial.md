# Seguridad vial: vidas ahorradas y riesgo por kilómetro

**Elaboración propia.** Dos indicadores de la página [Seguridad vial](/movilidad/seguridad-vial) que ningún organismo publica tal cual. Ingesta en `ingestion/vial.py`; cálculo en `transform/models/marts/vial_espana.sql` y `vial_riesgo_vehiculo.sql`.

## 1. Vidas ahorradas frente a la tasa de 2003

**Pregunta.** ¿Cuántas personas más habrían muerto en las carreteras si el riesgo por habitante se hubiera quedado como en 2003?

**Fórmula** (para cada año *t* desde 2003, en `vial_espana`):

- tasa de 2003 = fallecidos de 2003 / población de 2003
- `fallecidos_esperados_tasa_2003` = tasa de 2003 × población del año *t* (redondeado)
- `vidas_ahorradas_2003` = fallecidos esperados − fallecidos registrados en *t*

**Por qué 2003.** Es el último año antes del descenso fuerte (5.399 fallecidos a 30 días) y el anterior a las grandes medidas de la década: el Plan Estratégico de Seguridad Vial 2005-2008, el permiso por puntos (julio de 2006) y la reforma del Código Penal (diciembre de 2007). No se usa 1989, el año con más muertos, porque hasta 1992 la DGT solo contaba los muertos en las primeras 24 horas y la cifra a 30 días de esos años es una estimación (×1,30). Desde 1993 la serie es a 30 días.

**Fuentes.** Fallecidos a 30 días: DGT, series históricas del Anuario estadístico de accidentes. Población a 1 de enero: padrón continuo del INE (`poblacion_territorios`).

**Limitaciones.**

- No es un efecto causal. Mide la diferencia con un mundo en el que la tasa por habitante no hubiera cambiado. Esa diferencia mezcla muchas cosas: coches más seguros (airbag, ESP, frenada automática), autovías que sustituyen a carreteras convencionales, más vigilancia y sanciones, mejor atención sanitaria, la crisis de 2008 (menos tráfico, menos jóvenes conduciendo) y la pandemia de 2020.
- Usa la población, no el tráfico. Si se condujera menos por persona, saldrían «vidas ahorradas» sin que la carretera fuera más segura. La página da también la tasa por vehículo-km para comprobarlo.
- Los fallecidos a 30 días de 2003 a 2010 son una estimación de la DGT (factores correctores a partir del seguimiento de una muestra de heridos hospitalizados). Desde 2011 se calculan con la metodología que describe el anexo del Anuario.
- La suma de varios años es una suma de diferencias, no un recuento de personas concretas.

## 2. Riesgo por kilómetro en moto frente a en turismo

**Pregunta.** Por cada kilómetro recorrido, ¿cuánto más se muere en moto que en coche?

**Fórmula** (`vial_riesgo_vehiculo`, por año desde 2016):

- fallecidos por 1.000 millones de vehículos-km = 1.000 × conductores y pasajeros fallecidos a 30 días (DGT, tabla 17 del Anuario) / millones de vehículos-km (Eurostat `road_tf_vehmov`, tráfico en territorio nacional de vehículos españoles y extranjeros)
- moto = motocicletas + ciclomotores (Eurostat da los dos juntos: `MOTO_MOP`)
- `riesgo_relativo_turismo` = tasa del vehículo / tasa de los turismos del mismo año

**Exclusiones.** Antes de 2016 los vehículos-km de las motos se calculaban de otra forma: la serie salta de 1.535 millones en 2015 a 3.864 en 2016. Esos años no se usan. Peatones, ciclistas y patinetes no tienen denominador oficial de distancia, así que su riesgo por km no se calcula. Tampoco el de cada tipo de vía: el Ministerio solo publica vehículos-km de la Red de Carreteras del Estado, no de las autonómicas, provinciales y urbanas.

**Limitaciones.**

- El denominador es una estimación del Ministerio de Transportes, enviada a Eurostat a partir de aforos y encuestas. Cada fallecido cuenta al vehículo en el que iba, no al que causó el accidente.
- Los vehículos-km son de vehículo, no de persona: en un coche viajan de media más personas que en una moto, así que el riesgo por persona-km del turismo sería algo menor que el que sale aquí.
- Las motos circulan más en verano, en fin de semana y por carreteras de curvas, y lo usan sobre todo hombres de 25 a 54 años. El cociente compara el riesgo total de cada modo tal como se usa, no el de la misma persona en el mismo viaje.

## 3. Otras cuentas de la página (no son indicadores nuevos)

- **Fallecidos por millón de habitantes** de España, comunidades y provincias: fallecidos de la DGT entre población del padrón. En provincias pequeñas la cifra salta mucho de un año a otro, así que el mapa usa la media de tres años (fallecidos de los tres años entre la suma de la población de los tres años).
- **Fallecidos por 100.000 vehículos**: fallecidos entre el parque de la tabla 16 del Anuario de la DGT. La DGT publica la misma tasa por 10.000 vehículos, con un decimal.
- **Objetivo de 2030 de cada país europeo**: la mitad de sus fallecidos de 2019, según el Marco de la UE de seguridad vial 2021-2030 (Visión Cero) y la Declaración de La Valeta.
- **Toxicología**: de 2016 a 2019 las memorias del Instituto Nacional de Toxicología dan el porcentaje de cada sustancia sobre los conductores positivos. Aquí se pasa al total de conductores analizados (porcentaje sobre positivos × positivos / analizados). Desde 2022 el umbral de alcohol baja de 0,3 a 0,1 g/l, así que esos años no se comparan del todo con los anteriores.
