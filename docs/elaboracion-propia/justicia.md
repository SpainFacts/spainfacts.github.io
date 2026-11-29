# Justicia: espera estimada en los juzgados y presos por delito registrado

**Elaboración propia.** Dos indicadores de la página [Justicia, policía y prisiones](/sociedad/justicia-y-prisiones) que ningún organismo publica tal cual. Todo el cálculo es código abierto: ingesta en `ingestion/justicia.py`, modelos en `transform/models/marts/justicia_asuntos.sql` y `justicia_europa.sql`.

## 1. Espera estimada en los juzgados (`justicia_asuntos.meses_espera`)

**Pregunta.** Si mañana no entrara ningún asunto nuevo, ¿cuántos meses tardarían los juzgados en terminar lo que tienen pendiente, al ritmo al que resolvieron ese año?

**Fórmula.**

    meses_espera = asuntos en trámite al final del año / asuntos resueltos en el año × 12

Es la tasa de pendencia del CGPJ pasada a meses. Se calcula para España, cada comunidad (territorio de su Tribunal Superior de Justicia), cada provincia y cada jurisdicción (civil, penal, contencioso-administrativa, social y el total), desde 2001.

**Fuente.** CGPJ, series estadísticas de actividad de los órganos judiciales (`Series Asuntos.xlsx` y `Series Asuntos por Provincias.xlsx`): asuntos ingresados, resueltos y en trámite al final del año.

**Exclusiones y particularidades.**
- España no incluye los órganos centrales (Tribunal Supremo, Audiencia Nacional, juzgados centrales): es la suma de los 17 TSJ que publica el CGPJ.
- El TSJ de Andalucía incluye Ceuta y Melilla; para la litigiosidad por habitante se suma su población.
- Se descartan los valores cero del fichero provincial, que son huecos (Albacete en 2023).
- El fichero provincial no tiene Ceuta ni Melilla.

**Contraste con la cifra oficial.** El CGPJ publica la *duración media estimada de los asuntos terminados* por tipo de órgano (`justicia_duraciones`). Mide otra cosa: cuánto duraron los asuntos que se terminaron ese año, no cuánto tardaría en salir lo que espera. En 2025, en lo social, la oficial (juzgados de lo social) es de 12,2 meses y la propia (toda la jurisdicción social) de 13,6; en lo civil, 9,2 (primera instancia) frente a 9,7; en lo contencioso, 10,1 (juzgados) frente a 12,4. La propia sale algo más alta cuando la pila crece (tasa de resolución menor que 1) y más baja cuando se vacía.

**Limitaciones.**
- Es una media de todo el trabajo pendiente: mezcla asuntos urgentes que salen en días con pleitos que duran años, y asuntos antiguos encallados.
- Supone que se mantiene el ritmo de resolución del año.
- En lo penal, la mayoría de los asuntos son diligencias de instrucción que se archivan pronto, así que la espera penal es corta aunque los juicios penales no lo sean. Por eso conviene leerla con la duración oficial de los juzgados de lo penal.
- Un «asunto» del CGPJ no es un pleito completo: un mismo caso puede contar en varios órganos (instrucción, juzgado de lo penal, audiencia).

## 2. Presos por cada 100 delitos registrados (`justicia_europa.presos_por_100_delitos`)

**Pregunta.** ¿Cuánta prisión usa cada país para una misma cantidad de delincuencia registrada? Es la «paradoja presos/delitos»: países con pocos delitos registrados y muchos presos, y al revés.

**Fórmula.**

    presos_por_100_delitos = presos (año t) / (homicidios + robos con violencia + robos con fuerza en inmuebles + hurtos registrados en el año t) × 100

con los presos de Eurostat `crim_pris_cap` (PRIS_ACT_CAP, número) y los delitos de Eurostat `crim_off_cat` (ICCS0101, ICCS0401, ICCS0501 e ICCS0502, número). Solo se calcula si el país informa de los cuatro delitos ese año. La página usa el último año de cada país en los cinco últimos años con dato.

**Por qué esa cesta.** Son delitos que existen en todos los códigos penales y que la policía registra de forma parecida, con mucho volumen. Se dejan fuera los que dependen mucho de la definición nacional o de cuánto se investiga (violencia sexual, drogas, fraude, corrupción).

**Contraste.** Se da también `presos_por_100k_hab / homicidios_por_100k_hab` (presos por cada homicidio anual por habitante), con el homicidio como delito mejor medido. Para España las dos cuentas apuntan en el mismo sentido frente a Francia, Alemania o los Países Bajos.

**Serie de España.** En la página se compara además la evolución de los presos por 100.000 habitantes (Eurostat) con las infracciones penales conocidas por 1.000 habitantes del Ministerio del Interior (`crimen_serie_larga`), en índice 2010 = 100.

**Limitaciones.**
- Los presos de un año son el resultado de condenas de muchos años; la duración de las penas pesa tanto como el número de delitos. El indicador no dice si las penas son altas o bajas, ni si se encarcela «demasiado».
- Los delitos registrados dependen de cuánto se denuncia: donde la denuncia es fácil o la exige el seguro (países nórdicos), hay muchos más hurtos registrados y el cociente baja.
- España comunica a Eurostat hurtos y robos según sus categorías; los hurtos de menos de 400 euros, que son delito leve, pueden quedar fuera, lo que bajaría la cesta de España y subiría su cociente. Por eso se da también el cociente con homicidios.
- Los presos incluyen preventivos y, en algunos países, menores o internos en centros psiquiátricos penitenciarios.

## Otras cifras de la página que conviene conocer

- **Jueces de España en Eurostat:** pasan de 11,6 por 100.000 habitantes en 2016 a 6,4 en 2017 por un cambio en lo que España comunica (no hay una caída real de jueces). Se avisa en la página.
- **Situación procesal de los presos:** la hoja de 2011 del libro anual de Instituciones Penitenciarias repite la de 2012 y la fila de totales de 2010 no suma sus componentes; se recalcula el total y se publican solo los años que cuadran con la distribución por comunidades (falta 2011).
- **Presos por comunidad:** cuentan dónde está la cárcel, no de dónde es el preso.
