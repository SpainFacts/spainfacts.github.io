# España y el dinero de la Unión Europea: saldo, Next Generation y absorción

**Elaboración propia.** La Comisión Europea publica cuánto gasta en cada Estado miembro y cuánto recibe de cada uno, pero dejó de publicar el **saldo operativo** con el marco financiero 2021-2027. Tampoco hay una cifra oficial del saldo acumulado en euros constantes, de lo que el Estado presupuesta del Mecanismo de Recuperación y Resiliencia frente a lo que gasta, ni de la absorción de los fondos de cohesión por comunidad autónoma. SpainFacts calcula estos cuatro indicadores con datos oficiales y código abierto.

Ingesta en `ingestion/fondosue.py`, modelos en `transform/models/staging/stg_fondosue_ue.sql` y `transform/models/marts/fondosue_*.sql`, página en `pages/cuentas-publicas/fondos-europeos.md`.

## Fuentes

| Fuente | Qué da | Licencia |
|---|---|---|
| Comisión Europea, [EU spending and revenue 2000-2025](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (Excel) | Gasto asignado por Estado miembro y rúbrica; recursos propios (aranceles, IVA, RNB, plástico, correcciones) y RNB de cada país; tabla aparte de NextGenerationEU desde 2021 | CC BY 4.0 (aviso legal de la Comisión) |
| Eurostat [gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) y [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) | Fondos del MRR recibidos (subvenciones y préstamos) y gasto de las AAPP financiado con ellos, en millones, % del PIB y % de la asignación | CC BY 4.0 |
| IGAE, [ejecución mensual del presupuesto del Estado](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (libro Excel mensual, hojas «MRR») | Créditos, obligaciones y pagos del servicio 50 (Mecanismo de Recuperación y Resiliencia) por sección, capítulo y programa | Reutilización (Ley 37/2007) |
| Comisión Europea, [Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (Socrata: [gayr-92qh](https://cohesiondata.ec.europa.eu/d/gayr-92qh) 2014-2020, [pbbz-hmfu](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu) 2021-2027) | Importe UE planificado y pagos acumulados de la UE por programa, fondo y año | CC BY 4.0 |
| Eurostat e INE (`poblacion_paises`, `poblacion_territorios`, `deflactor`, `deflactor_paises`) | Población y deflactores | CC BY 4.0 / Ley 37/2007 |

## 1. Saldo operativo con el presupuesto de la UE

Método de la Comisión (*operating budgetary balance*), el que publicaba en sus informes financieros hasta 2020:

1. **Gasto operativo** de cada país `OE_i` = gasto asignado total − administración (rúbrica 5 hasta 2020, 7 desde 2021). Desde 2021 la tabla principal de la Comisión **no incluye NextGenerationEU**, que va en una tabla aparte; el saldo operativo se calcula sin NGEU.
2. **Contribución nacional** `NC_i` = recursos propios sin los aranceles (recurso RPT): hasta 2020 la línea «national contribution»; desde 2021, recurso IVA + recurso RNB + reducción bruta + recurso plástico + saldos y ajustes. Los aranceles se excluyen porque se cobran en el puerto de entrada aunque la mercancía vaya a otro país (efecto Rotterdam).
3. **Saldo operativo** `OB_i = OE_i − NC_i × ΣOE / ΣNC`: la contribución se reescala para que financie exactamente el gasto operativo de todos los países, de modo que **la suma de los saldos de todos los países es cero cada año** (comprobado en las pruebas).
4. En % de la RNB del país (la que publica la Comisión en el mismo Excel), en euros constantes del último año con datos con el índice de precios armonizado de cada país (`deflactor_paises`) y por habitante con `poblacion_paises`.

Se publica también el **saldo contable** (gasto total − recursos propios totales) para quien quiera la cifra sin ajustes.

**Next Generation (saldo estimado).** NGEU se financia con deuda de la UE que se devolverá entre 2028 y 2058 con cargo a los presupuestos futuros, en proporción a la RNB de cada país. Se estima `NGEU_i − (RNB_i / ΣRNB) × ΣNGEU`: lo recibido menos la parte de la devolución que le tocaría a cada país si se repartiera hoy según su peso en la renta de la UE. Es una aproximación: la clave real de devolución dependerá de los recursos propios que existan entonces.

**Saldo acumulado.** Suma desde 2000 de los saldos operativos en euros constantes (`saldo_operativo_acum_meur_real`), y por habitante la suma de los saldos por habitante de cada año (`saldo_operativo_acum_eur_hab_real`). El Excel de la Comisión empieza en 2000; 1986-1999 no está en un fichero descargable equivalente y no se incluye.

**Contribuyente neto.** Un país es contribuyente neto un año si su saldo operativo es negativo. Con estos datos, España lo es por primera vez en 2025 (saldo operativo sin NGEU); contando el saldo estimado de NGEU, sigue siendo receptora.

## 2. Next Generation: recibido y gastado frente a otros países

Directamente de Eurostat (cuentas nacionales): `gov_rrf_fa` (flujo F2R_F4R, transferencias netas) para lo recibido y `gov_rrf_use` para el gasto financiado con el MRR. La **asignación** de cada país se estima como `100 × Σ millones / Σ % de la asignación` de los años en que Eurostat publica ambos (si el porcentaje acumulado llega al 5 %); sirve para expresar la asignación por habitante, no sustituye a la decisión de ejecución del Consejo.

## 3. MRR en el presupuesto del Estado: presupuestado frente a gastado

Mismo planteamiento que `ingestion/gasto_oculto.py`: de cada año se toma el **último libro mensual** de ejecución de la IGAE (diciembre en los años cerrados, el último mes publicado en el año en curso, marcado `es_parcial`) y de él las hojas del Mecanismo de Recuperación y Resiliencia (servicio 50). Se excluye la hoja de REACT-EU («MRR 26 51»), que no es del MRR.

- **Presupuestado** = crédito definitivo (crédito inicial + modificaciones). En los años de presupuesto prorrogado la IGAE añade una columna «Adaptación a.c.m. prórroga», que se resta de las modificaciones para no contarla dos veces.
- **Gastado** = obligaciones reconocidas; **pagado** = pagos realizados.
- **Ejecución** = obligaciones / crédito definitivo; **sin ejecutar** = crédito definitivo − obligaciones.
- Por **ministerio** (sección), **capítulo** económico y **componente** del Plan de Recuperación (código C01-C31 que aparece en el nombre del programa; seed `fondosue_componentes`).

Cautelas: el crédito no gastado del servicio 50 se puede incorporar al año siguiente, así que los créditos de varios años no se suman sin más; la suma de programas no cuadra exactamente con el total de secciones, y en 2021 faltan hojas de algunos ministerios. Solo cubre el MRR que gestiona la Administración General del Estado: lo transferido a comunidades y ayuntamientos cuenta como obligación del Estado cuando se transfiere, no cuando lo gastan ellos.

## 4. Absorción de los fondos de cohesión

**Absorción** = pagos acumulados de la UE (anticipos y reembolsos de gasto certificado) / importe UE planificado del periodo, a final de cada año.

- **Por país**: suma por país, fondo y año de los datasets de la Cohesion Open Data Platform. Se incluyen FEDER, FSE/FSE+, Fondo de Cohesión, FTJ, FEAD, IEJ, FEADER y FEMP/FEMPA; se excluyen los fondos de interior (AMIF, BMVI, ISF), los de vecindad y preadhesión, y los programas de Reino Unido y países no miembros (seed `fondosue_fondos`). La fila «Política de cohesión» es el subtotal sin FEADER ni pesca.
- **Por comunidad autónoma**: solo los programas regionales, cuyo título empieza por el nombre de la comunidad (FEDER, FSE/FSE+ y, en 2014-2020, FEADER). El nombre se normaliza (sin acentos ni signos) y se cruza con los códigos INE 01-19. Los programas plurirregionales y estatales (también invierten en las comunidades) no se reparten, así que la absorción por comunidad no suma la de España.
- Por habitante con la población más reciente (no hay una serie de euros reales: los importes del periodo están en euros corrientes de la programación).

## Limitaciones

- Sin datos de 1986-1999 en el saldo.
- El cuadro de mando del MRR de la Comisión (desembolsos por fecha, hitos y objetivos cumplidos) es una aplicación Qlik sin descarga abierta: no se incluye.
- El reparto territorial del MRR por comunidad (conferencias sectoriales) y la PAC por comunidad (FEGA) no están cargados.
- Si ves un error, [abre una incidencia](https://github.com/SpainFacts/spainfacts.github.io/issues) con el enlace a la fuente.
