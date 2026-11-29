# El Congreso en datos: indicadores de elaboración propia

**Elaboración propia.** El Congreso de los Diputados publica en datos abiertos el voto de cada diputado en cada votación del Pleno y, en su buscador, todas las iniciativas con sus fechas. No publica, en cambio, cuánto coinciden los grupos al votar, con quién saca adelante el Gobierno sus votaciones ni si el Gobierno contesta en plazo las preguntas escritas. SpainFacts los calcula a partir de esos datos. Página: `/sociedad/congreso`.

Todo el cálculo es código abierto y se puede repetir: ingesta en `ingestion/congreso.py`, modelos en `transform/models/staging/stg_congreso_*.sql` y `transform/models/marts/congreso_*.sql`, y los seeds `congreso_grupos`, `congreso_gobiernos` y `congreso_legislaturas_fechas`.

## 1. Coincidencia de voto entre grupos (`congreso_coincidencia`)

**Fuente.** Datos abiertos de votaciones del Congreso, legislaturas X a XV (2011-2026): un JSON por votación con el voto de cada diputado y su grupo.

**Método.**

1. Por cada votación y grupo se cuentan síes, noes, abstenciones y «no vota». La **posición del grupo** es la opción más votada por sus diputados (Sí, No o Abstención). Si las dos más votadas empatan, el grupo queda «Dividido»; si no vota nadie, «No vota».
2. Para cada par de grupos A y B y cada legislatura: **coincidencia** = votaciones en que A y B tuvieron la misma posición / votaciones en que los dos tuvieron posición (Sí, No o Abstención). Se excluyen las votaciones por asentimiento (sin voto individual).
3. **Coincidencia esperada**: la que habría si cada grupo votara al azar con sus propias frecuencias de Sí, No y Abstención en la legislatura: `f_si(A)·f_si(B) + f_no(A)·f_no(B) + f_abs(A)·f_abs(B)`. Es la referencia para leer la observada: en el Congreso se vota Sí a muchas cosas (tratados, dictámenes), así que dos grupos coinciden bastante aunque no pacten nada. Lo informativo es la diferencia entre observada y esperada.

**Exclusiones.** El Grupo Mixto (y el Plural en la XIV) reúne partidos que votan distinto: su posición mayoritaria no es la de ningún partido y se deja fuera. Pares con menos de 100 votaciones comunes, fuera.

**Limitaciones.** Cada votación pesa lo mismo: una enmienda menor cuenta igual que unos presupuestos. La posición del grupo oculta a los diputados que votan distinto (la columna `disciplina_pct` de `congreso_grupos_voto` mide cuántos lo hacen). Un diputado que cambia de grupo vota con las siglas que le da el Congreso en cada votación.

## 2. Con quién saca adelante el Gobierno las votaciones (`congreso_apoyos_gobierno`, `congreso_votaciones.gobierno_pierde`)

**Base.** Votaciones con voto individual en las que la mayoría del grupo parlamentario del presidente del Gobierno votó Sí y que se aprobaron. El Gobierno de cada día sale del seed `congreso_gobiernos` (presidente, grupo del presidente, socio de coalición, en funciones).

- **Apoyo** de un grupo = parte de esas votaciones en que el grupo votó también Sí.
- **Decisivo** = parte en que los síes del grupo fueron necesarios: si se hubieran abstenido, la votación no habría salido (`a_favor − síes del grupo ≤ en_contra`; en las de mayoría absoluta, `a_favor − síes del grupo < 176`).
- **Derrota del Gobierno** (`gobierno_pierde`) = el grupo del presidente votó Sí y la votación se rechazó, o votó No y se aprobó. Una abstención del grupo del Gobierno no cuenta como derrota.

**Resultado de cada votación.** Se calcula con los totales: aprobada si hay más síes que noes o si fue por asentimiento. Las votaciones de conjunto de leyes orgánicas y las de investidura en primera votación necesitan 176 síes (se detectan por el título). Otras mayorías cualificadas (reformas de estatutos, nombramientos) no se detectan y se tratan como mayoría simple.

**Limitaciones.** Las votaciones que el Gobierno no lleva al Pleno porque sabe que las perdería no aparecen. Muchas votaciones son proposiciones no de ley y mociones de la oposición, sin efecto jurídico. El grupo del socio de coalición cuenta como un grupo más.

## 3. Plazo de respuesta a las preguntas escritas (`congreso_preguntas_plazo`, `congreso_preguntas_plazo_dias`)

**Base legal.** Reglamento del Congreso, art. 190: el Gobierno contesta por escrito «dentro de los veinte días siguientes a su publicación». Art. 90: los plazos en días se cuentan en días hábiles y se excluyen los periodos sin sesiones (enero, julio y agosto).

**Por qué una muestra.** El export JSON del buscador de iniciativas trae las fechas de registro y de calificación, pero no la de publicación de la pregunta ni la de llegada de la respuesta. La única fecha final que se puede obtener en bloque es la de **cierre** (consultando el buscador día a día por fecha de cierre), y el cierre es el día en que el BOCG **publica la respuesta**, una o dos semanas después de recibirla. Contar de la calificación al cierre suma dos retrasos que no son del Gobierno (la publicación de la pregunta, unos 6 días, y la de la respuesta, unos 12) y da un «fuera de plazo» de entre el 77 % y el 96 % según la legislatura (XII, XIV y XV), cuando con las fechas de la ficha sale entre el 1,5 % (XV) y el 68 % (XII con Rajoy). La columna `fuera_plazo_cierre_pct` deja ese sesgo a la vista. La ficha de cada pregunta (`mostrarDetalle`) sí trae los trámites con sus fechas: «Publicación desde … hasta …», «Gobierno / Contestación desde … hasta …» y «Concluido desde … hasta …». Leerla cuesta una petición por pregunta (más de 100.000 por legislatura), así que se lee una **muestra aleatoria** (semilla fija, números de expediente 184/1 a 184/último sorteados sin reemplazo): 300 en la XV y la XIV, 400 en la XII y 150 en la XIII.

**Método.**

- **Publicación** = fin del trámite «Publicación» en el BOCG; **contestación** = fin del trámite «Gobierno / Contestación» (llega la respuesta).
- **Contestada** = resultado «Tramitado por completo sin req. acuerdo o decisión».
- **Días hábiles** = de la publicación a la contestación, de lunes a viernes de febrero a junio y de septiembre a diciembre. No se descuentan festivos (si acaso, se cuentan días de más).
- **Fuera de plazo** = contestada en más de 20 días hábiles; porcentaje sobre las contestadas de la muestra, con su intervalo de confianza al 95 % (Agresti-Coull).
- **Al límite** = contestada entre el día hábil 15 y el 20.
- **Gobierno** = el del presidente en ejercicio el día de la publicación.
- `fuera_plazo_cierre_pct` repite el cálculo con calificación y cierre para dejar a la vista el sesgo de esa aproximación.

**El resto de preguntas** (`congreso_preguntas_resumen`, `congreso_preguntas_mensual`) se presenta sin juicio de plazo: preguntas registradas, contestadas, caducadas y mediana de días de la calificación a la publicación de la respuesta (`mediana_dias_cierre`), por grupo y por mes. El grupo que pregunta son las siglas entre paréntesis del primer autor.

**Limitaciones.** La caída del retraso entre la XII y la XV es grande; el fin del trámite «Contestación» se interpreta como la entrada de la respuesta (en la ficha le sigue «Concluido» y la publicación), pero no se puede descartar que el Congreso haya cambiado en algún momento la forma de anotar esa fecha. La XIII (mayo-diciembre de 2019, Gobierno en funciones) tiene pocas contestadas en la muestra (26). La muestra no permite desglosar por grupo ni por ministerio. Se interpreta el fin del trámite «Contestación» como la llegada de la respuesta; las prórrogas o las preguntas convertidas en orales, si las hay, aparecen como trámites distintos y no se tratan aparte. Las sesiones extraordinarias de enero o julio no se tienen en cuenta. Las preguntas que caducan con la disolución no entran en el porcentaje (no tienen respuesta).

## 4. Habitantes por escaño (`congreso_circunscripciones`)

`habitantes_por_escano` = población de la provincia el 1 de enero del año de constitución (INE, desde 1996) / diputados iniciales elegidos allí. `indice_representacion` = (escaños de la provincia / 350) / (población de la provincia / población de España). La LOREG da a cada provincia un mínimo de dos escaños (uno a Ceuta y a Melilla) y reparte el resto por población: las provincias poco pobladas quedan por encima de 1.

## Otras definiciones

- **Diputados iniciales**: los elegidos que tomaron posesión al constituirse la cámara (alta hasta 7 días después); el resto son **sustitutos**.
- **Nuevos**: diputados iniciales cuyo «Apellidos, Nombre» normalizado (sin tildes ni signos) no aparece en ninguna legislatura anterior desde la I. Un cambio de grafía del nombre sobrestima los nuevos.
- **Edad**: a la fecha de alta, con la fecha de nacimiento de la ficha del diputado (X-XV).
- **Tiempo de tramitación de las leyes**: del registro al día 15 del mes de cierre (el buscador se consulta por mes de cierre: error de ±15 días).
