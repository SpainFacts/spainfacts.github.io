# Impuestos: concentración y progresividad en frío del IRPF

**Elaboración propia.** La Agencia Tributaria (AEAT) publica el IRPF por deciles de rendimientos y por tramos, pero no publica tal cual la curva de concentración de la cuota, el reparto por grandes grupos (mitad inferior, 10 % y 1 % superior) ni cuánto pagaría una misma renta real en años distintos. SpainFacts los calcula a partir de las tablas oficiales. Página: `/cuentas-publicas/impuestos`. Código: `ingestion/impuestos.py` y `transform/models/marts/impuestos_irpf_*.sql`.

## Fuentes

- AEAT, **Distribución de las declaraciones de IRPF** (`DistribucionesIRPF.xlsx`, actualización de la nota 3 del Informe Anual de Recaudación Tributaria 2020). Por ejercicio (2003-) y comunidad de régimen común: deciles D01-D10 de rendimientos y cuantiles P99, P999 y P9999 (1 %, 0,1 % y 0,01 % superior), con número de declaraciones, rendimientos y cuota resultante de la autoliquidación.
- AEAT, **Estadística de los declarantes del IRPF**, tablas por tramos de rendimientos e imputaciones (2007-) de las partidas cuota resultante de la autoliquidación, base imponible general y base imponible del ahorro.
- INE, IPC medio anual (`mother.deflactor`) y padrón (`mother.poblacion_territorios`).

## Indicadores

### Reparto por grupos (`impuestos_irpf_reparto`)

Para cada año y territorio, suma de los deciles de la AEAT:

| Grupo | Deciles |
|---|---|
| 50 % inferior | D01-D05 |
| 40 % intermedio | D06-D09 |
| 10 % superior | D10 |
| 1 %, 0,1 %, 0,01 % superior | P99, P999, P9999 (dentro de D10) |

`cuota_pct` = cuota del grupo / cuota total (fila TOT de la AEAT) × 100; igual para rendimientos y declaraciones. `tipo_medio_pct` = cuota / rendimientos del grupo.

### Curva de concentración (`impuestos_irpf_curva`)

Puntos (x, y) con x = porcentaje acumulado de declaraciones ordenadas de menos a más rendimientos e y = porcentaje acumulado de cuota (y de rendimientos). Puntos 0, 10, ..., 90 y 100 a partir de los deciles; 99, 99,9 y 99,99 como 100 menos el peso de P99, P999 y P9999. Es la curva cuya área con la diagonal da el índice de concentración que publica la AEAT; la distancia a la curva de rendimientos es el índice de Kakwani (también publicado por la AEAT y recogido en `impuestos_irpf_territorios`).

### Tipo medio para una misma renta real (`impuestos_irpf_tipo_renta_real`)

1. Cada año se forman grupos sin solapes: D01 ... D09, D10 menos P99, P99 menos P999, P999 menos P9999 y P9999.
2. Para cada grupo: rendimiento medio por declaración en euros constantes (`rendimientos / declaraciones × factor del deflactor`) y tipo medio (`cuota / rendimientos`).
3. Para cada renta de referencia (12.000, 20.000, 30.000, 45.000, 60.000, 100.000 y 200.000 euros de `anio_base`) se toman los dos grupos consecutivos cuyo rendimiento medio la rodea y se interpola linealmente el tipo medio. Fuera del rango de los grupos queda NULL.

Mide a la vez el efecto de la inflación sobre una tarifa, unos mínimos y unas reducciones fijados en euros nominales (progresividad en frío) y los cambios de ley (gravamen complementario de 2012-2014, reforma de 2015, reducciones por rendimientos del trabajo de 2018-2024...). No separa uno de otro.

### Límites de los tramos en euros constantes (`impuestos_irpf_tramos`)

Los tramos de la estadística (hasta 1.500, 6.000, 12.000, 21.000, 30.000, 60.000, 150.000 y 601.000 euros) son los mismos desde 2007. `limite_*_eur_real` = límite nominal × factor del deflactor de ese año: lo que vale ese límite en euros de `anio_base`.

## Limitaciones

- **Régimen común.** No hay datos de País Vasco ni Navarra (IRPF foral). La fila de España es la suma del régimen común; su cuota por habitante se calcula con la población de España sin esas dos comunidades.
- **Declaraciones, no personas.** Una declaración conjunta cuenta una vez y puede reunir a varias personas. Quien no está obligado a declarar y no declara no aparece.
- **Solo quien paga en el reparto por deciles.** La AEAT excluye las declaraciones que darían tipo medio negativo; en la práctica el número de declaraciones coincide con las que tienen cuota resultante positiva (16,7 millones en 2023 frente a 24 millones de liquidaciones). Por eso el reparto de los deciles es entre quienes pagan; la tabla de tramos, que sí incluye todas, dice cuántas no pagan.
- **Rendimientos** son la suma de rendimientos del trabajo, del capital, de actividades económicas, ganancias patrimoniales e imputaciones antes de reducciones; no es la base imponible ni la renta disponible.
- **Interpolación lineal.** Dentro de cada grupo el tipo no es constante; la interpolación entre medias de grupos es una aproximación, más gruesa en las rentas altas, donde los grupos son más anchos.
- **Cuota resultante de la autoliquidación**: lo que corresponde pagar por el año, antes de restar retenciones y pagos a cuenta; no incluye cotizaciones sociales.
