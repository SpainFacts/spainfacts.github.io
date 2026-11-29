# Coste de la vida: minutos de trabajo e inflación según los ingresos del hogar

**Elaboración propia.** Dos indicadores de la página [Coste de la vida y poder adquisitivo](https://spainfacts.org/economia/coste-de-la-vida) que ningún organismo publica tal cual: cuántos minutos de trabajo cuesta cada producto o servicio y cuánto han subido los precios para los hogares con distintos ingresos. Todo se recalcula con código abierto: ingesta en `ingestion/costevida.py`, modelos en `transform/models/marts/costevida_minutos_trabajo.sql` y `costevida_inflacion_ingresos.sql`, y correspondencias en `transform/seeds/costevida_*.csv`.

## 1. Minutos de trabajo (`costevida_minutos_trabajo`)

**Fórmula.** minutos = precio en euros / (salario por hora / 60). Las horas son minutos / 60.

**Salario por hora.** Coste salarial total por hora efectiva de la Encuesta Trimestral de Coste Laboral del INE ([tabla 6040](https://www.ine.es/jaxiT3/Tabla.htm?t=6040)): ambas jornadas; industria, construcción y servicios. Media simple de los cuatro trimestres del año; solo años con los cuatro trimestres publicados (el año en curso no entra). Es salario **bruto** (antes del IRPF y de las cotizaciones del trabajador) e incluye pagas extraordinarias y atrasos: con el salario neto harían falta más minutos. Es la media de todos los asalariados, no el salario de una persona concreta.

**Precios.** Cada concepto usa un precio en euros de una fuente oficial, del mismo año que el salario:

| Concepto | Precio | Fuente | Años |
|---|---|---|---|
| Un litro de aceite de oliva, una docena de huevos, un litro de leche semidesnatada, un kilo de pan, un kilo de pollo, un kilo de café, una cajetilla de tabaco | Valor unitario (gasto / cantidad) de la Encuesta de Presupuestos Familiares; huevos × 12 (el INE da el precio por huevo) y cigarrillos × 20 | INE, [tabla 73844](https://www.ine.es/jaxiT3/Tabla.htm?t=73844) | 2016-2025 |
| La compra de alimentos de una semana (una persona) | Cesta fija, ver abajo | INE, tabla 73844 | 2016-2025 |
| Un depósito de gasolina (50 litros) | Media anual del precio semanal de la gasolina 95 en España con impuestos (años con al menos 45 semanas) × 50 | Comisión Europea, Weekly Oil Bulletin (mart `mercado_energia_carburantes`) | 2008- |
| La factura de la luz de un mes (250 kWh) | Media de los dos semestres del precio por kWh de un hogar que consume 2.500-5.000 kWh al año, con todos los impuestos y cargos fijos prorrateados × 250 | Eurostat nrg_pc_204 (mart `mercado_energia_hogares`) | 2008- |
| El alquiler de un piso, un mes | Mediana del alquiler mensual de las viviendas colectivas (pisos) | INE, Estadística de Vivienda en Alquiler (mart `vivienda_alquiler`) | 2011-2024 |

**Cesta de la compra semanal.** Para que solo cambien los precios, las cantidades son fijas: para cada alimento y bebida no alcohólica de la tabla 73844 (seed `costevida_epf_productos`, columna `en_cesta`; 72 productos con dato en 2016-2025) se toma la cantidad media consumida por persona y año, se promedia entre 2016 y 2025 y se divide entre 52 semanas. Cada año la cesta se valora al valor unitario de ese año. Solo entran productos con cantidad en todos los años, y el año solo se calcula si todos tienen precio. No incluye comidas fuera de casa, alcohol ni tabaco.

**Limitaciones.** El valor unitario de la EPF es un precio medio pagado: si los hogares pasan a marcas blancas o formatos más grandes, baja aunque el precio de cada artículo no cambie (el IPC sí controla la calidad). La luz de Eurostat es un precio medio por kWh para una banda de consumo, no la factura de un contrato concreto; 250 kWh al mes es un consumo típico de un hogar, no la media oficial. El alquiler mediano es el de los contratos declarados a Hacienda, no el de los anuncios. Las fuentes de precios no empiezan todas el mismo año, así que cada concepto tiene su propio primer año.

## 2. Inflación según los ingresos del hogar (`costevida_inflacion_ingresos`)

**Idea.** El IPC pondera los precios con la cesta de un hogar medio. Los hogares con menos ingresos gastan más proporción en alimentos y energía; los de más ingresos, en restaurantes, viajes y coche. Si los precios de unos suben más que los de otros, la inflación que sufre cada hogar es distinta.

**Pesos.** Distribución porcentual del gasto por subgrupos (3 dígitos COICOP 2018) de la Encuesta de Presupuestos Familiares para cada tramo de ingresos mensuales netos regulares del hogar ([INE 73823](https://www.ine.es/jaxiT3/Tabla.htm?t=73823), 2016-2025): hasta 499 €, 500-999, 1.000-1.499, 1.500-1.999, 2.000-2.499, 2.500-2.999, 3.000-4.999 y 5.000 o más, y el total. Se quita el **alquiler imputado** de las viviendas en propiedad (unos 22 % del gasto de la EPF), porque el IPC no lo incluye, y los pesos que quedan se reescalan para sumar 1.

Se usa la tabla por tramos de ingresos y no la de quintiles de gasto (73828) porque la de quintiles solo da grupos de 2 dígitos y no permite quitar el alquiler imputado: el grupo de vivienda de los hogares con menos gasto pesaría mucho más de lo que pagan de verdad.

**Precios.** Índices nacionales de subgrupos del IPC base 2025 ([INE 76126](https://www.ine.es/jaxiT3/Tabla.htm?t=76126)). Cada subgrupo de la EPF se casa con su subgrupo del IPC (seed `costevida_epf_ipc`; la clasificación es la misma salvo detalles: el gasto médico de la EPF va al índice de servicios ambulatorios, el transporte de mercancías al de transporte de pasajeros y los equipos de ocio al de otros artículos recreativos).

**Fórmula.** Laspeyres encadenado cada diciembre, como el propio IPC. Para el tramo h y el mes m del año Y:

- L(h, m) = Σ_s w(h, s, Y−1) × I(s, m) / I(s, diciembre de Y−1), con w los pesos de la EPF del año Y−1 (o los de la última EPF publicada si aún no existe) e I el índice del subgrupo s.
- Índice(h, m) = 100 × Π_{k=2018}^{Y−1} L(h, diciembre de k) × L(h, m).

Base: diciembre de 2017 = 100 (los pesos de 2016 no se usan porque la EPF base 2016 tiene un subgrupo de enseñanza sin índice en diciembre de 2016). La web enseña el índice con la media de 2019 = 100 y la tasa anual (índice del mes / índice de 12 meses antes − 1). Se añade el IPC general oficial reescalado igual para comparar.

**Comprobación.** Con los pesos del total de hogares la réplica sigue al IPC oficial de cerca (subida desde 2019 del 28,7 % frente al 28,6 % en octubre de 2026), aunque el INE pondera con la Contabilidad Nacional, con más detalle (subclases) y con los gastos de los no residentes.

**Limitaciones.** Los tramos son de ingresos del hogar, no por persona: en los tramos bajos abundan los hogares de una persona y de pensionistas, y en los altos los hogares grandes. El tramo «hasta 499 €» tiene pocos hogares en la muestra y su cesta es más inestable. Dentro de cada subgrupo se supone que todos los hogares compran los mismos productos (el aceite de oliva y el de girasol pesan igual para todos dentro de «Alimentos»), así que la diferencia real puede ser algo mayor. No incluye la cuota de la hipoteca ni el coste de la vivienda en propiedad.

## Fuentes y licencias

INE (reutilización libre citando la fuente): IPC 76126, 76128, 76159; EPF 73823, 73828, 73844, 73991, 10627; ETCL 6040; Estadística de Vivienda en Alquiler. Eurostat (CC BY 4.0): nrg_pc_204, prc_ppp_ind, earn_nt_net. Comisión Europea (reutilización según la Decisión 2011/833/UE): Weekly Oil Bulletin.
