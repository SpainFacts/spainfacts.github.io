# Precio de la electricidad: indicadores de elaboración propia

**Elaboración propia.** Ningún organismo publica tal cual estos cuatro indicadores de la página [El precio de la electricidad](/energia-clima/precio-de-la-luz). Se calculan con datos oficiales y código abierto: ingesta en `ingestion/luz.py`, cruce horario en `transform/models/staging/stg_luz_horario.sql` y resultados en `transform/models/marts/luz_mayorista_anual.sql` y `luz_hogar_tipo.sql`.

## Datos de partida

- **Precio horario del mercado diario español**: REE, API ESIOS, indicador 600 filtrado a España, desde el 1/4/2014. Desde el 1/10/2025 el mercado es cuartohorario: el precio de cada hora es la media simple de sus cuatro cuartos.
- **Generación peninsular por tecnología**: visor de demanda en tiempo real de REE (curvas de 5 minutos, mart `electricidad_horaria`), en MW medios de cada hora, desde 2015. Solo las horas con al menos 6 de los 12 intervalos de 5 minutos.
- **Término de energía del PVPC**: ESIOS 1013 (tarifa 2.0A, peaje por defecto, abril de 2014 - mayo de 2021) y 1001 (tarifa 2.0TD, península, desde junio de 2021).
- **Impuestos**: seed `luz_impuestos_tramos` (BOE) y precio medio mensual del mercado diario de OMIE para la condición de los 45 €/MWh.
- Horas en hora peninsular. El día del cambio de hora de octubre tiene 25 horas y el de marzo 23; se tratan como horas normales.

## 1. Horas por debajo de 10 €/MWh y su relación con la solar y la eólica

- `horas_bajo_10` = número de horas del año con precio < 10 €/MWh. `horas_bajo_10_pct` = esas horas / horas con precio × 100.
- `horas_cero_o_negativo` = horas con precio ≤ 0.
- `cuota_solar_pct` = Σ generación solar (fotovoltaica + térmica) / Σ generación total peninsular × 100, sobre las horas del año con dato del visor. Igual para `cuota_eolica_pct`.
- La página cruza las dos cosas en un gráfico de dispersión por año. **Limitación**: es una asociación, no una medida de causa. Las horas baratas dependen también de la hidráulica, la demanda, las exportaciones, el bombeo y las baterías. 2014 solo cubre abril-diciembre y no se usa.

## 2. «Descuento solar»

- `precio_horas_centrales_eur_mwh` = media del precio de las horas que empiezan a las 12, 13, 14 y 15 h (12 a 16 h).
- `precio_punta_tarde_eur_mwh` = media de las horas que empiezan a las 19, 20 y 21 h (19 a 22 h).
- `descuento_solar_pct` = (1 − centrales / punta) × 100. Positivo: el mediodía es más barato que la tarde.
- Media simple de las horas, sin ponderar por la demanda. Las franjas son fijas todo el año (en invierno la punta de la tarde empieza antes).

## 3. Precio capturado y apuntamiento de la solar y la eólica

- `capturado_solar_eur_mwh` = Σ (precio horario × generación solar de la hora) / Σ generación solar de la hora. Igual para la eólica.
- `apuntamiento_solar_pct` = capturado / media simple del precio en las mismas horas (las que tienen dato de generación) × 100.
- **Limitaciones**: solo el mercado diario; no incluye la retribución regulada (RECORE), los contratos bilaterales o a plazo (PPA), los servicios de ajuste ni los vertidos (la energía que no se produce por restricciones o precios negativos no entra en la ponderación). La generación es la del visor de tiempo real, no la medida definitiva de liquidación.

## 4. Coste de la energía de un hogar tipo con PVPC

- Consumo supuesto: 3.500 kWh al año (el de la banda DC de Eurostat va de 2.500 a 4.999 kWh), repartido por igual entre los días y las horas (media simple del precio, sin el perfil de consumo de REE, que solo existe para la 2.0TD).
- Precio del día `p_d` = media del término de energía del PVPC de sus horas (€/MWh).
- Tipos del día: IEE `t_d` y IVA `i_d` del seed. Entre el 26/6/2021 y el 31/12/2024 el IVA rebajado (10 % o 5 %) solo se aplica si el precio medio mensual del mercado diario de OMIE del mes anterior supera 45 €/MWh; si no, 21 %.
- Coste anual = 3,5 MWh × media de los días de [ `p_d` × (1 + `t_d`) × (1 + `i_d`) ]. Se desglosa en energía (3,5 × media de `p_d`), IEE e IVA.
- Euros constantes con `ref('deflactor')` (IPC anual del INE, euros del último año completo).
- **No incluye**: el término de potencia (peajes, cargos y margen de comercialización por kW contratado), el alquiler del contador, el bono social ni el tope mínimo del IEE por kWh. El IEE se aplica en la realidad también sobre el término de potencia, así que el cálculo lo infravalora un poco.
- **Discontinuidad**: la 2.0TD (desde junio de 2021) cambió la estructura de peajes y cargos entre el término de energía y el de potencia; el salto de 2021 mezcla el precio y ese cambio.
- El año en curso se calcula con los días que van y se presenta en términos anuales (`es_parcial`).

## Comprobaciones

- La media anual de los precios horarios de ESIOS coincide con la media aritmética anual de OMIE con diferencias de céntimos (por ejemplo, 2024: 63,0 €/MWh en las dos).
- El IVA medio de 2024 sale del 13,7 %: 10 % en enero, febrero y de julio a diciembre, y 21 % de marzo a junio, porque el mercado bajó de 45 €/MWh entre febrero y mayo.
