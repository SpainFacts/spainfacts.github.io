# Deuda pública: indicadores de elaboración propia

**Elaboración propia.** La página [Deuda pública](/cuentas-publicas/deuda) usa datos oficiales del Banco de España, Eurostat y el Tesoro Público, y calcula cinco indicadores que ningún organismo publica tal cual. Todo el cálculo está en los modelos `transform/models/marts/deuda_*.sql` (ingesta en `ingestion/deuda.py`).

## 1. Deuda por habitante en euros constantes

`deuda_mensual.deuda_eur_hab_real`, `deuda_sectores.deuda_eur_hab_real`, `deuda_paises.deuda_eur_hab_real`.

- **Fórmula:** deuda PDE (millones de €) × 1.000.000 / población × factor del deflactor del año.
- **Deuda:** Banco de España, cuadro 11.b (mensual, saldo a fin de mes) para España; Eurostat `gov_10dd_edpt1` (GD, 31 de diciembre) para la comparación entre países.
- **Población:** padrón del INE (`poblacion_territorios`, España) en las tablas de España; población de Eurostat (`poblacion_paises`) en la comparación entre países. Los meses de un año cuyo padrón aún no se ha publicado usan el último disponible (`anio_poblacion`).
- **Inflación:** `deflactor` (IPC del INE, media anual) para España; `deflactor_paises` (IPCA de cada país) para la comparación. Un saldo de fin de mes se deflacta con la media anual de su año; en el año en curso, con la media de los meses publicados.
- **Limitaciones:** no es lo que debe cada persona, sino una escala. La serie real empieza en 1996 (primer año del deflactor). En los países sin euro, los euros son al tipo de cambio de cada año: la serie real de esos países mezcla inflación y tipo de cambio.

## 2. Días de gasto público que se van en intereses

`deuda_paises.dias_gasto_intereses` = 365 × intereses (D41PAY, `gov_10dd_edpt1`) / gasto total de las AAPP (TE, `gov_10a_main`), ambos en moneda nacional y del mismo año. `intereses_gasto_pct` es la misma proporción en %.

- Es una forma de expresar el peso de los intereses en el presupuesto: si todo el gasto del año se repartiera por igual entre sus días, cuántos se llevarían los intereses.
- Los intereses son devengados (contabilidad nacional), no los pagos de caja del Tesoro.

## 3. Intereses frente al gasto en educación

`deuda_paises.intereses_frente_educacion_pct` = 100 × intereses en % del PIB / gasto de las AAPP en educación (COFOG GF09, `gov_10a_exp`) en % del PIB, mismo año y país.

- COFOG se publica un año más tarde que la notificación PDE: el último año de este indicador va uno por detrás del de la deuda.
- Los dos porcentajes vienen redondeados a una décima por Eurostat; el cociente hereda ese redondeo (error máximo de unos pocos puntos en países con gasto en educación bajo).

## 4. Prima de riesgo

`deuda_bono_10.diferencial_alemania_pb` = 100 × (rendimiento del bono a 10 años del país − el de Alemania), medias mensuales de Eurostat `irt_lt_mcby_m` (criterio de convergencia de Maastricht). Es la prima de riesgo habitual, pero con medias mensuales: no coincide con el cierre diario que publica la prensa.

## 5. Descomposición de la variación de la deuda en % del PIB

`deuda_dinamica`. Con la notificación PDE de Eurostat (`gov_10dd_edpt1`, sector S13, en millones de moneda nacional) y el PIB nominal (B1GQ, sector S1):

```
d_t = 100 × D_t / Y_t
g_t = Y_t / Y_{t-1} − 1

variación             = d_t − d_{t-1}
déficit primario      = −100 × (B9_t + D41PAY_t) / Y_t
intereses             =  100 × D41PAY_t / Y_t
crecimiento del PIB   = −d_{t-1} × g_t / (1 + g_t)
ajuste stock-flujo    = variación − (déficit primario + intereses + crecimiento)
```

- La identidad sale de `D_t = D_{t-1} + déficit_t + ajuste_t`, dividida por `Y_t`.
- El ajuste stock-flujo es el **residuo**: recoge la compra o venta de activos financieros (préstamos, acciones, ayudas a la banca de 2012), la variación de los depósitos del Tesoro, la diferencia entre intereses devengados y pagados, las primas y descuentos de emisión y la revalorización de la deuda en divisas. No se ha cruzado con el cuadro oficial de ajuste entre déficit y deuda que acompaña a la notificación (el Banco de España lo publica en sus cuadros 11.8 y 11.9), así que no se desglosa.
- `deuda_pib_pct` se recalcula con los importes; puede diferir en una décima del dato redondeado que publica Eurostat.
- `tipo_implicito_pct` = intereses del año / deuda a fin del año anterior: el coste medio aparente de la deuda.
- **Exclusiones:** años sin dato del año anterior (el primero de cada país) y países sin alguno de los cuatro importes.

## Fuentes

- Banco de España, Boletín Estadístico, capítulo 11 (`be11.zip`, cuadros 11.b y 11.13). Reutilización libre citando la fuente.
- Eurostat `gov_10dd_edpt1`, `gov_10a_main`, `gov_10a_exp`, `irt_lt_mcby_m`. CC BY 4.0.
- Tesoro Público, estadísticas mensuales de la deuda del Estado (XLSX 02, 03 y 10 y sus históricos).
