# La escuela por dentro: gasto por alumno de la pública y su relación con PISA

**Elaboración propia.** Dos tablas de la página [La escuela por dentro](https://spainfacts.org/sociedad/escuela-y-profesorado) que ningún organismo publica tal cual. Se calculan con datos oficiales del Ministerio de Educación, Formación Profesional y Deportes (EDUCAbase), de los informes españoles de PISA del Instituto Nacional de Evaluación Educativa (INEE) y del IPC del INE.

Código: ingesta en `ingestion/escuela.py`, modelos `transform/models/marts/escuela_gasto_ccaa.sql` y `escuela_ccaa_resumen.sql`.

## 1. Gasto de la consejería por alumno de la pública

**Qué responde.** ¿Cuánto gasta cada comunidad autónoma en cada alumno de sus colegios e institutos públicos? El Ministerio publica el gasto de cada consejería, pero no dividido entre los alumnos de la pública, y su gasto incluye lo que paga a la concertada.

**Fórmula** (tabla `escuela_gasto_ccaa`):

```
gasto_publica     = gasto de la consejería en enseñanza no universitaria, sin capítulos financieros
                    - gasto de la consejería en conciertos y subvenciones a centros privados
alumnos_publica   = media del alumnado de régimen general en centros públicos de los dos cursos
                    que tocan el año natural (el que acaba en el año y el que empieza)
gasto_por_alumno  = gasto_publica / alumnos_publica
euros constantes  = gasto_por_alumno × factor del deflactor de SpainFacts (IPC general del INE)
```

**Datos.**
- Estadística del Gasto Público en Educación (EDUCAbase, `economicas/gasto/series`): serie 2, gasto en instituciones no universitarias por administración, fila «NN Comunidad - Consejería/Departamento de Educación», con la cobertura «Excluidos capítulos financieros»; serie 7, gasto en conciertos y subvenciones a la enseñanza privada. Miles de euros corrientes, liquidado.
- Estadística de las Enseñanzas no universitarias (EDUCAbase, `no-universitaria/alumnado/matriculado/series/AlumnadoGen`): alumnado de régimen general por titularidad y comunidad. No se usan los avances provisionales.
- Deflactor: `ref('deflactor')`, euros del último año completo.

**Exclusiones y limitaciones.**
- Ceuta y Melilla no tienen consejería: su enseñanza la gestiona el Ministerio y quedan fuera.
- No incluye el gasto educativo de ayuntamientos (mantenimiento de colegios, escuelas infantiles municipales) ni el del Ministerio en la comunidad (becas, programas).
- Las competencias de cada consejería no son idénticas: comedor, transporte, escuelas infantiles de 0 a 2 años, educación de adultos y enseñanzas de régimen especial pueden entrar en unas y no en otras. El denominador solo cuenta régimen general.
- Cuota y cupo: el País Vasco y Navarra financian con sus propios tributos y tienen más gasto por habitante en casi todas las partidas; su gasto por alumno no es comparable sin tener en cuenta esa diferencia de ingresos.
- No se ajusta por coste de vida ni por dispersión de la población (las comunidades con muchos centros rurales pequeños necesitan más profesores por alumno).

## 2. Resumen por comunidad: PISA, recursos y trayectoria

**Qué responde.** ¿Las comunidades que gastan más por alumno o tienen menos alumnos por profesor sacan mejores resultados en PISA? Es una descripción de la relación, **no un efecto causal**.

**Contenido** (tabla `escuela_ccaa_resumen`, una fila por comunidad y otra para España):
- `pisa_matematicas_2022`, `pisa_matematicas_2018`, `pisa_ciencias_2018`: medias publicadas por el INEE en los informes españoles (cuadro 2.1 de 2022; cuadros 2.1 y 2.2 de 2018).
- `pisa_cambio_matematicas` = 2022 − 2018.
- `pisa_brecha_privada_publica`: puntos de matemáticas 2022 de los centros privados (concertados y no concertados) sobre los públicos, sin descontar el nivel socioeconómico.
- `gasto_alumno_medio_eur_real`: media de 2013 a 2022 del indicador 1 (los años en que estudiaron los alumnos evaluados en 2022).
- `alumnos_por_profesor_publica`, `alumnos_por_grupo_eso_publica`, `idoneidad_15_pct`, `repetidores_eso_pct`: curso 2021-22, el de la prueba.
- `pisa_esperada_por_gasto` y `pisa_diferencia_esperada`:

```
recta de mínimos cuadrados, ajustada con las 17 comunidades (sin Ceuta ni Melilla):
    pisa_matematicas_2022 = a + b × gasto_alumno_medio_eur_real
pisa_esperada_por_gasto  = a + b × gasto de la comunidad
pisa_diferencia_esperada = pisa_matematicas_2022 − pisa_esperada_por_gasto
```

**Limitaciones.**
- Las medias de PISA por comunidad tienen un error típico de unos 2,5 a 4 puntos; diferencias de menos de unos 8 puntos no son significativas.
- El nivel socioeconómico y cultural de las familias (índice ISEC) explica buena parte de las diferencias entre comunidades y entre pública y privada. El informe español da los resultados ajustados por ISEC solo en figuras, que no se pueden extraer como datos, por lo que no se descuenta aquí.
- La recta usa 17 puntos y está muy influida por el País Vasco y Navarra, con gasto alto por su régimen foral.
- Comunidad de Madrid, matemáticas 2018: la cifra del cuadro 2.2 aparece fuera de orden en el informe y no se ha podido confirmar; se deja vacía.
- La lectura de 2022 y la de 2018 no se usan: la de 2018 no se publicó para España por anomalías en las respuestas y la de 2022 por comunidad solo viene en figuras.
