# Balance del sector público: patrimonio neto ampliado, pasivos contingentes e inversión neta acumulada

**Elaboración propia.** Ningún organismo publica en un solo cuadro el «balance» de las administraciones públicas españolas con lo que tienen (activos financieros y no financieros), lo que deben (pasivos), lo que han avalado y lo que han prometido en pensiones. SpainFacts lo arma con tablas oficiales de Eurostat (que para España compilan el Banco de España, la IGAE y el INE) y lo presenta por residente, en euros constantes, en la página [El balance de España](/cuentas-publicas/balance-del-estado).

Código: ingesta `ingestion/balance.py`, modelos `transform/models/marts/balance_*.sql` y `transform/models/staging/stg_balance_paises.sql`.

## Qué es oficial y qué es suma propia

| Concepto (`balance_resumen.cod_concepto`) | Origen | Fórmula |
|---|---|---|
| Activos financieros (`ACT_FIN`) | Oficial | nasa_10_f_bs, S13, consolidado, activos, F |
| Pasivos financieros (`PAS_FIN`) | Oficial | nasa_10_f_bs, S13, consolidado, pasivos, F |
| Patrimonio financiero neto (`PFN`) | Oficial | nasa_10_f_bs, BF90 = ACT_FIN − PAS_FIN |
| Capital fijo neto (`CAP_FIJO`) | Oficial | nama_10_nfa_bs, S13, N11N (desde 2012) |
| Patrimonio neto con el capital fijo (`PN_CAP`) | **Propio** | PFN + CAP_FIJO |
| Pasivos contingentes (`CONT`) | **Propio** | FGT − FGO_PC + TLGCE (sin consolidar) + OFF_PPP, todo S13 |
| Patrimonio neto ampliado (`PN_AMPL`) | **Propio** | PFN − CONT |
| Derechos de pensión devengados (`PENS`) | Oficial (suma de dos esquemas) | nasa_10_pens1, F63_LE, S13PS + S13PBX |
| Fondo de Reserva (`FRSS`) | Oficial | Informe anual a las Cortes de la Seguridad Social |
| Gasto corriente aproximado (`balance_cuenta.cod_partida = 'GC'`) | **Propio** | TE − P51G − D9PAY (gov_10a_main) |
| Inversión neta (`INV_NETA`, `balance_inversion.inversion_neta_*`) | **Propio** (resta de dos datos oficiales) | P51G − P51C |
| Inversión neta acumulada desde 2008 (`inversion_neta_acum_2008_*`) | **Propio** | Σ desde 2008 hasta t de (P51G − P51C) × factor de euros constantes |

## Método

**Por residente y en euros constantes.** Todo importe se pasa a euros constantes del último año completo (`anio_base`) con el factor del IPC del INE (`deflactor`) para España y del IPCA de Eurostat (`deflactor_paises`) para los demás países, y se divide por la población media de Eurostat (`poblacion_paises`). Los saldos (activos, pasivos, patrimonio) son a 31 de diciembre; se deflactan con el IPC medio del año, igual que el resto de la web. 1995 queda sin euros constantes porque el deflactor empieza en 1996.

**% del PIB.** Con el PIB a precios corrientes de nama_10_gdp del mismo año. Cuando Eurostat publica el % (gov_10a_main, gov_cl_*, S13PU y S1P de nasa_10_pens1) se usa el suyo.

**Pasivos contingentes (`CONT`).** Se suman:
- las garantías concedidas por las AAPP (FGT: puntuales más estandarizadas, como los avales ICO a empresas);
- menos las garantías puntuales a empresas públicas (FGO_PC), porque la deuda avalada de esas empresas ya está dentro de sus pasivos;
- los pasivos de las entidades controladas por las AAPP pero clasificadas fuera de ellas (TLGCE: empresas públicas financieras y no financieras). España solo publica el dato **sin consolidar**, así que incluye lo que esas empresas deben a las propias administraciones (préstamos del Estado a empresas públicas), que se cuenta dos veces: la suma sobrestima;
- las colaboraciones público-privadas fuera de balance (OFF_PPP, valor de capital ajustado).
No se suman los préstamos dudosos (F4M2): son activos en riesgo, no pasivos. Es un **tope**: supone que todas las garantías se ejecutan y que las administraciones asumen todos los pasivos de sus empresas, lo que no ocurre en la práctica (las empresas públicas tienen sus propios activos e ingresos).

**Patrimonio neto ampliado (`PN_AMPL`).** PFN − CONT. Es el patrimonio financiero neto en el caso extremo anterior. No incluye activos no financieros.

**Patrimonio neto con el capital fijo (`PN_CAP`).** PFN + capital fijo neto. Es un **mínimo** del patrimonio total: Eurostat no publica para España los terrenos (N211N) ni otros activos no producidos de las AAPP. El capital fijo se valora a coste de reposición menos el desgaste (método del inventario permanente), no a precio de venta: muchos de esos activos (carreteras, cuarteles) no se pueden vender.

**Derechos de pensión (`PENS`).** S13PS (Seguridad Social) + S13PBX (planes de prestación definida de empleados públicos registrados fuera de las cuentas centrales; en España, clases pasivas). Solo años de referencia trienales (2015, 2018, 2021). Se enseñan como **memoria**: no se restan del patrimonio porque no son deuda exigible (ni negociables ni protegidos frente a cambios legales) y porque, si se contaran, habría que contar también el valor de las cotizaciones futuras, que la tabla no recoge. La tasa de descuento y los supuestos demográficos cambian entre ediciones.

**Gasto corriente aproximado (`GC`).** Gasto total (TE) menos formación bruta de capital fijo (P51G) y transferencias de capital pagadas (D9PAY). Quedan dentro la variación de existencias y las adquisiciones netas de activos no producidos, que gov_10a_main no separa en la descarga usada (pequeñas, pero en algún año, como la venta o compra de suelo o de licencias de espectro, pueden mover décimas del PIB).

**Inversión neta acumulada desde 2008.** Para cada año t ≥ 2008: suma de (P51G − P51C) de 2008 a t, cada año pasado a euros constantes de `anio_base`; luego se divide por la población de t (€ por residente) o por el PIB de t en euros constantes (% del PIB). Si falta algún año del país, queda en NULL. Positivo: desde 2008 el capital público ha crecido (se ha invertido más de lo que se ha desgastado); negativo: ha menguado. 2008 se elige como último año antes de los recortes de inversión de la crisis. El consumo de capital fijo es una estimación de contabilidad nacional (vidas útiles medias), no un inventario físico del estado de las infraestructuras.

## Limitaciones

- Los pasivos financieros del balance no son la deuda PDE (la de la página [Deuda](/cuentas-publicas/deuda)): van a valor de mercado e incluyen otras cuentas pendientes de pago. Las dos cifras no se deben restar ni comparar como si fueran la misma.
- Consolidado: no cuenta lo que unas administraciones deben a otras. El Fondo de Reserva, invertido sobre todo en deuda española, casi desaparece en el balance consolidado.
- El capital fijo de las AAPP solo tiene detalle desde 2012 para España; la vivienda pública, desde 1995.
- Los importes de pasivos contingentes de otros países vienen en moneda nacional: la comparación se hace en % del PIB.
- Préstamos del Estado a la Seguridad Social: están dentro del balance consolidado (se anulan), por eso no aparecen aparte; la página no los desglosa.
