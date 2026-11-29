# Tu nómina y tus impuestos: cálculo de la nómina de un asalariado

**Elaboración propia.** La página [Tu nómina y tus impuestos](https://spainfacts.org/cuentas-publicas/tu-nomina) calcula, para un salario bruto anual, el coste laboral, las cotizaciones a la Seguridad Social, el IRPF y el salario neto de un asalariado; estima el IVA y los impuestos especiales que paga al gastar; reparte el total entre las funciones del gasto público, y sitúa el salario en la distribución salarial. Ningún organismo publica estas cifras para cualquier salario y comunidad. Todo se recalcula con código abierto:

- parámetros legales en seeds versionados con año y referencia: `transform/seeds/nomina_irpf_escalas.csv` (generado con `python -m ingestion.nomina --seed-escalas`), `nomina_irpf_parametros.csv` y `nomina_cotizaciones.csv`;
- cálculo en SQL en la macro `transform/macros/nomina_calculo.sql` (gráficas fijas: `nomina_curva`, `nomina_ccaa_salarios_tipo`, `nomina_evolucion`);
- el mismo cálculo en JavaScript en `src/lib/components/CalculadoraNomina.svelte` (calculadora, en el navegador, sin servidor). Las dos versiones dan lo mismo: en 540 casos de `nomina_curva` (9 salarios × 15 comunidades × 4 años) la diferencia máxima es de 0,005 euros (redondeo).

## 1. Cotizaciones a la Seguridad Social (Régimen General)

- **Base de cotización** = salario bruto anual, con el tope de 12 × base máxima mensual del año. Se supone que el salario se cobra repartido en el año (las pagas extra prorrateadas), así que el tope anual es doce veces el mensual.
- **Base mínima**: no se aplica. Si el salario no llega a la base mínima anual, se entiende que es a tiempo parcial (con jornada completa sería ilegal por debajo del SMI) y se cotiza por el salario real.
- **Tipos** (% de la base), iguales en 2022-2025 salvo el MEI:

| Concepto | Empresa | Trabajador |
|---|---|---|
| Contingencias comunes | 23,60 | 4,70 |
| Desempleo, contrato indefinido | 5,50 | 1,55 |
| Desempleo, contrato temporal | 6,70 | 1,60 |
| FOGASA | 0,20 | — |
| Formación profesional | 0,60 | 0,10 |
| Accidentes de trabajo y enfermedades profesionales | 1,00 | — |
| MEI 2023 / 2024 / 2025 | 0,50 / 0,58 / 0,67 | 0,10 / 0,12 / 0,13 |

- **Accidentes de trabajo**: depende de la actividad (tarifa de primas de la DA 4ª de la Ley 42/2006); se toma el 1,00 % del epígrafe de trabajos exclusivos de oficina (0,65 IT + 0,35 IMS). La OCDE no lo incluye en su cuña, por eso sus cotizaciones de empresa son un punto más bajas.
- **Cotización de solidaridad (desde 2025)**: sobre la parte del salario por encima de la base máxima: entre 1 y 1,1 veces, 0,92 % (0,77 empresa + 0,15 trabajador); entre 1,1 y 1,5 veces, 1,00 % (0,83 + 0,17); por encima de 1,5 veces, 1,17 % (0,98 + 0,19).
- **Fuentes**: Órdenes de cotización PCM/244/2022 (BOE-A-2022-5063), PCM/74/2023 (BOE-A-2023-2472), PJC/51/2024 (BOE-A-2024-1691) y PJC/178/2025 (BOE-A-2025-3780); MEI y solidaridad según las disposiciones transitorias de la Ley General de la Seguridad Social que recogen esas órdenes.

## 2. IRPF

Solo rendimientos del trabajo; tributación individual.

1. **Rendimiento neto previo** = bruto − cotizaciones del trabajador.
2. **Reducción por obtención de rendimientos del trabajo** (art. 20 LIRPF), sobre el rendimiento neto previo (RN), en tramos `importe − pendiente × (RN − desde)`:
   - 2022: 5.565 € hasta 13.115 €; luego 5.565 − 1,5 × (RN − 13.115); nula desde 16.825 €.
   - 2023: 6.498 € hasta 14.047,50 €; luego 6.498 − 1,14 × (RN − 14.047,50); nula desde 19.747,50 €.
   - 2024 y 2025: 7.302 € hasta 14.852 €; de 14.852 a 17.673,52 €, 7.302 − 1,75 × (RN − 14.852); de 17.673,52 a 19.747,50 €, 2.364,34 − 1,14 × (RN − 17.673,52).
3. **Otros gastos deducibles**: 2.000 € (art. 19.2.f LIRPF). No se aplican los incrementos por movilidad geográfica o discapacidad.
4. **Base liquidable** = RN − 2.000 − reducción (mínimo 0).
5. **Cuotas íntegras** estatal y autonómica: `escala(base liquidable) − escala(mínimo personal y familiar)`, cada una con su escala y su mínimo. Si la base es menor que el mínimo, la cuota es 0.
6. **Mínimo personal y familiar**: contribuyente; incremento por edad (65 y 75 años); por descendientes (1.º, 2.º, 3.º, 4.º y siguientes) e incremento por menores de 3 años. La calculadora reparte por defecto el mínimo por descendientes al 50 % (hijos comunes con el otro progenitor) y permite aplicarlo entero. La parte autonómica usa los importes propios de Andalucía, Illes Balears, Canarias (desde 2024), Galicia, Comunidad de Madrid, Comunitat Valenciana y Principado de Asturias (2025); las demás usan los estatales.
7. **Deducción por obtención de rendimientos del trabajo (2025, DA 61ª LIRPF)**: 340 € si el bruto es menor de 16.576 €; 340 − 0,2 × (bruto − 16.576) hasta 18.276 €. Se limita a la cuota íntegra (estatal + autonómica).
8. **IRPF** = cuota estatal + cuota autonómica − deducción. Es el impuesto anual que resulta de la declaración, no la retención mensual de la nómina, que la empresa calcula con el procedimiento de retenciones del Reglamento del IRPF y que se ajusta al hacer la declaración.

**Fuentes**: AEAT, Manual práctico de Renta 2022, 2023, 2024 y 2025: capítulo 3 (fase 3, reducción), capítulo 14 (mínimos estatales y autonómicos), capítulo 15 (escalas estatal y autonómicas) y capítulo 18 (deducción de 2025). Las escalas se leen de las páginas HTML del manual y se comprueba que la cuota acumulada de cada tramo cuadra con la que publica el manual. Cuando una comunidad tiene dos escalas (Comunitat Valenciana 2022, Extremadura 2023), se usa la de «resto de contribuyentes», la general.

**Excluido por no verificable o no modelizable**: País Vasco y Navarra (IRPF foral, con escalas, reducciones y mínimos propios que no se han verificado con su normativa foral), Ceuta y Melilla (deducción del 60 % de la cuota por rentas obtenidas allí, que depende de la residencia efectiva), deducciones autonómicas en cuota (por alquiler, nacimiento, guardería, gastos educativos...), discapacidad, familia numerosa, maternidad, otras rentas, tributación conjunta y la obligación de declarar (con un solo pagador, hasta 22.000 € no hay que declarar y el impuesto final es la retención). El año 2026 no se incluye: la Orden de cotización de 2026 ya está publicada, pero el Manual práctico de Renta 2026 no.

## 3. Coste laboral, neto y cuña fiscal

- **Coste laboral** = bruto + cotizaciones de la empresa.
- **Salario neto** = bruto − cotizaciones del trabajador − IRPF.
- **Tipo efectivo** = (IRPF + cotizaciones del trabajador) / bruto.
- **Cuña fiscal** = (coste laboral − neto) / coste laboral, como la de la OCDE (que además resta prestaciones en efectivo, que aquí no hay porque el caso es un soltero sin hijos).
- En la calculadora, el **tipo marginal** es cuánto llega en neto de cada 100 € más de coste laboral (se calcula con 100 € más de salario bruto).

## 4. Salarios tipo y evolución (`nomina_ccaa_salarios_tipo`, `nomina_evolucion`)

- **Salarios tipo**: percentil 25, mediana y percentil 90 del salario bruto anual por trabajador de España del último año de la Encuesta Anual de Estructura Salarial (INE, tabla 28191).
- `nomina_ccaa_salarios_tipo`: esos tres salarios con la normativa del último año en cada comunidad; `diferencia_neto_media_ccaa_eur` es la diferencia con la media simple de las 15.
- `nomina_evolucion`: cada salario tipo se pasa a euros constantes del año base del deflactor (salario × factor del año de la encuesta) y luego a euros de cada año 2022-2025 (salario real / factor del año). Con la normativa de ese año se calcula el neto, que se vuelve a pasar a euros constantes. Así, la variación del neto real se debe solo a las normas (tramos sin actualizar, cotizaciones, reducciones), no a los sueldos. Deflactor: IPC medio anual del INE (`deflactor`).

## 5. Impuestos indirectos (aproximación)

1. **Gasto del hogar**: de la Encuesta de Presupuestos Familiares (INE, tabla 73795, último año) se toma el gasto medio por unidad de consumo del tramo de ingresos mensuales netos del hogar en que cae el neto mensual (neto anual / 12). Se multiplica por las unidades de consumo del hogar (1 + 0,3 por hijo, escala OCDE modificada sin otros adultos) y se limita al neto (no se supone que se gasta más de lo que se ingresa).
2. **Tipo implícito**: (IVA, D211, + impuestos especiales y sobre consumos concretos, D214A, de las administraciones públicas, Eurostat `gov_10a_taxag`) / gasto en consumo final de los hogares (P31_S14, Eurostat `nama_10_fcs`) del último año con dato.
3. **Impuestos indirectos** = gasto del hogar × tipo implícito.

Limitaciones: el gasto de la EPF incluye el alquiler imputado de la vivienda en propiedad, que no paga IVA; el tipo implícito es una media de todos los hogares (el tipo real depende de en qué se gaste: alimentos al 4 %, alquiler exento, carburantes y tabaco con impuestos especiales altos); parte del IVA recaudado procede de la vivienda nueva, de los sectores exentos y de las compras de las administraciones, así que el tipo sobre el consumo de los hogares está algo sobrestimado; el tramo de la EPF es el del hogar, no el de la persona. Es una aproximación de orden de magnitud y la página lo indica.

## 6. A qué se destinan tus impuestos

El total que paga la persona (cotizaciones de la empresa y del trabajador, IRPF e indirectos estimados) se reparte en proporción al gasto de las administraciones públicas por funciones (COFOG, `cuentas_gastos.porcentaje_gasto_total`, último año). Es un reparto ilustrativo: los ingresos públicos no están afectados a gastos concretos (salvo, en parte, las cotizaciones, que financian sobre todo pensiones y desempleo), y el gasto se financia también con deuda.

## 7. Posición en la distribución

Percentil aproximado del salario bruto por interpolación lineal entre los percentiles 10, 25, 50, 75 y 90 de la Encuesta Anual de Estructura Salarial del último año (España y la comunidad elegida). Por debajo del percentil 10 o por encima del 90 solo se dice que está por debajo o por encima. La encuesta incluye el empleo a tiempo parcial y el de parte del año, por eso los percentiles bajos son menores que el SMI anual.

## 8. Comprobaciones

| Caso | Referencia oficial | Resultado del cálculo |
|---|---|---|
| OCDE, Taxing Wages 2025, soltero sin hijos, 67 % del salario medio (21.894,53 €) | IRPF 12,38 % del bruto; cotizaciones del trabajador 6,48 % | IRPF 12,23 % (media de las 15 comunidades; entre 11,6 % y 12,7 % según la comunidad); cotizaciones 6,48 % |
| OCDE 2025, 100 % del salario medio (32.678,40 €) | IRPF 17,06 %; neto 24.984,75 €; cotizaciones de la empresa 30,57 % | IRPF 16,97 % (16,2 %-17,6 %); neto medio 25.015,71 €; empresa 30,57 % sin accidentes de trabajo (31,57 % con el 1 %) |
| OCDE 2025, 167 % del salario medio (54.572,93 €) | IRPF 23,24 % | IRPF 23,20 % (22,2 %-24,2 %) |
| AEAT, Manual práctico de Renta 2024, cap. 3, caso práctico: rendimiento neto de 8.140 € | reducción de 7.302 € y rendimiento neto reducido de 838 € | igual (tramo 1 de 2024) |
| AEAT, Manual 2025, cap. 18: deducción por rendimientos del trabajo | 340 € por debajo de 16.576 €; se anula en 18.276 € | igual; con 17.000 € brutos, 255,20 € (340 − 0,2 × 424) |
| Escalas autonómicas y estatal 2022-2025 | cuota íntegra acumulada de cada tramo publicada en el Manual | cuadran todas las tablas (comprobación automática en `ingestion/nomina.py`) |

La OCDE no dice qué comunidad usa para la parte autonómica; sus resultados caen dentro del rango de las 15 comunidades y a menos de 0,2 puntos de su media simple. No ha sido posible contrastar casos concretos con el simulador Renta WEB de la AEAT (requiere sesión y no ofrece una API pública).
