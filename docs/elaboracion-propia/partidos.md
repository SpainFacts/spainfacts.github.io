# Financiación de los partidos: dinero por voto, peso del dinero público y deuda en meses de ingresos

**Elaboración propia.** Ni el Ministerio del Interior ni el Tribunal de Cuentas publican cuánto cobra un partido por cada voto, qué parte de sus ingresos es dinero público ni cuántos meses de ingresos debe a los bancos. SpainFacts lo calcula con sus propios datos oficiales: las resoluciones trimestrales de subvenciones del BOE, los anexos de los informes de fiscalización de los partidos del Tribunal de Cuentas y los resultados de las elecciones al Congreso.

Todo se puede repetir: ingesta en `ingestion/partidos.py`, modelos en `transform/models/staging/stg_partidos_*.sql` y `transform/models/marts/partidos_*.sql`, seeds `partidos_formaciones.csv` y `partidos_tcu_columnas.csv`. Página: `pages/transparencia/financiacion-de-partidos.md`.

## Indicadores

| Indicador | Modelo y columna | Fórmula |
|---|---|---|
| Subvención estatal por voto y año | `partidos_subvenciones_por_voto.eur_real_por_voto_anio` | subvención media anual de la legislatura (euros constantes) / votos al Congreso de la familia en las elecciones que la abren |
| Subvención estatal por escaño y año | `partidos_subvenciones_por_voto.eur_real_por_escano_anio` | igual, entre escaños |
| Peso del dinero público | `partidos_cuentas.dependencia_publica_pct`, `partidos_cuentas_totales.dependencia_publica_pct` | 100 × recursos públicos ordinarios / (públicos ordinarios + privados) |
| Deuda bancaria en años de ingresos | `partidos_cuentas.anios_ingresos_deuda`, `partidos_cuentas_totales.anios_ingresos_deuda` | deuda con entidades de crédito al cierre / (públicos ordinarios + privados) del mismo ejercicio; la página lo da en meses (× 12) |
| Peso de las donaciones | `partidos_cuentas.donaciones_pct` | 100 × donaciones / recursos privados |

## Dinero por voto y por escaño

1. **Pagos.** Cada fila del BOE es lo abonado a una formación en un trimestre (o varios: el título dice el trimestre en que se abona y el texto, a veces, «correspondientes al primer y segundo trimestre»). Funcionamiento ordinario y seguridad se suman. Se pasan a euros constantes con `ref('deflactor')` (IPC del INE) del año del ejercicio.
2. **Legislatura.** Cada pago se asigna a la legislatura vigente a mitad del (primer) trimestre que paga: la ley reparte la subvención según las últimas elecciones al Congreso (art. 3 de la LO 8/2007, antes LO 3/1987).
3. **Media anual.** Lo cobrado por cada familia en la legislatura se divide entre los años con dato (trimestres distintos con resolución de funcionamiento / 4). Así los trimestres que el BOE no publicó (2004-2006) no rebajan la media.
4. **Por voto y escaño.** La media anual se divide entre los votos y escaños de la familia en esas elecciones (`elecciones_partidos`, tipo 02, agrupados por `familia`).
5. **Media de la legislatura** (gráfica y KPI de la página): suma de las medias anuales de las familias con votos / suma de sus votos.

**Exclusiones.** Legislaturas con menos de 4 trimestres pagados (las de diciembre de 2015 y abril de 2019) y las anteriores a 1996 (antes las resoluciones solo están en PDF y no hay deflactor). Las familias sin votos propios en esas elecciones (UPN cuando iba en coalición con el PP, Compromís en 2016 con Podemos, el PAR con el PP...) quedan sin cifra por voto: su dinero no se suma a la familia con la que concurrió.

**Limitaciones.** Los pagos atrasados (suspensiones por periodo electoral en 2019 y 2023) se cuentan en el trimestre en que se abonan. Un tercio de la subvención se reparte por escaños y dos tercios por votos, pero solo cobran los partidos con escaño; por eso los partidos sin escaño no aparecen.

## Peso del dinero público y deuda

1. **Fuente.** Anexos de los informes de fiscalización de los estados contables de los partidos del Tribunal de Cuentas (ejercicios 2007-2020; informes 933, 988, 1.001, 1.042, 1.108, 1.262, 1.378, 1.468, 1.532 y 1.573). Se leen del PDF con la posición de cada palabra; el seed `partidos_tcu_columnas` dice, para cada página y columna, el concepto y el ejercicio (revisado a mano).
2. **Recursos públicos ordinarios.** El total del cuadro o, si no lo trae (2020), la suma de sus columnas: subvención estatal, autonómica, aportaciones de grupos de las Cortes Generales, de las asambleas autonómicas y de las entidades locales, y otras subvenciones. **No** incluyen las subvenciones electorales, que dependen del calendario electoral.
3. **Recursos privados.** Total del cuadro de financiación privada: cuotas de afiliados, aportaciones de cargos públicos (aparte desde 2014), donaciones y otros ingresos (financieros, actividades propias...).
4. **Deuda.** Deuda con entidades de crédito al cierre del ejercicio; se suman sus columnas (electoral y ordinaria, con y sin garantía hipotecaria) cuando el cuadro las separa.

**Una fila por formación.** El Tribunal fiscaliza cada formación por separado (PSOE y PSC, la federación EH Bildu y sus partidos, las coaliciones y los partidos que las forman). No se suman formaciones de una misma familia, porque el dinero que una coalición transfiere a sus partidos se contaría dos veces. Los totales de la página salen de las filas TOTAL de los cuadros del Tribunal.

**Exclusiones.** 2014, 2015 y 2018 no tienen cuadro de deuda en el informe. En 2016 la subvención estatal del cuadro incluye las subvenciones electorales de las generales de 2015 y 2016 (columna `incluye_electorales`), lo que sube ese año el peso del dinero público. Las fundaciones y entidades vinculadas no entran.

**Limitaciones.** Las formaciones fiscalizadas cambian cada año (las que reciben subvención pública; 25 en 2020), así que la serie del total no compara siempre el mismo grupo de partidos. Las cifras son las que los partidos rinden y el Tribunal revisa; el informe señala salvedades por partido que aquí no se recogen. La lectura del PDF puede fallar en una celda: si una cifra choca, compruébese en el anexo del informe.
