# Universidad: rendimiento de cada carrera y esfuerzo de la matrícula

**Elaboración propia.** Dos indicadores de la página [Universidad](https://spainfacts.org/sociedad/universidad) que ningún organismo publica tal cual. Se calculan con datos oficiales del Sistema Integrado de Información Universitaria (SIIU, Ministerio de Ciencia, Innovación y Universidades) y el IPC del INE.

Código: ingesta en `ingestion/universidad.py`, modelos `transform/models/marts/universidad_insercion.sql` y `universidad_precios.sql`.

## 1. Rendimiento de cada carrera a los cuatro años

**Qué responde.** ¿Qué carreras dan a la vez más empleo y más sueldo? La tasa de afiliación y la base de cotización miden cosas distintas: una carrera puede tener sueldos altos pero pocos titulados trabajando, o al revés.

**Fórmula** (tabla `universidad_insercion`, columnas `rendimiento_eur_real` y `puesto`):

```
rendimiento = base media de cotización anual (euros reales) × tasa de afiliación / 100
puesto      = orden de mayor a menor rendimiento entre los campos (o los ámbitos)
              de la misma cohorte, tipo de universidad, sexo y años después de egresar
```

Equivale a la base de cotización media por titulado, contando como cero a los que no están afiliados.

**Datos.**
- Tasa de afiliación: % de los egresados de grado de cada cohorte dados de alta en la Seguridad Social (cualquier régimen) en la fecha de referencia, 1 y 4 años después de egresar (SIIU, Estadística de afiliación a la Seguridad Social de los egresados universitarios, tablas `AFIL/GRADO_TASAAFIL/*_campo_sexo_tot`).
- Base media de cotización anual de los afiliados por cuenta ajena (`AFIL/GRADO_BCM/*_campo_sexo_tot`).
- Euros constantes con el deflactor de SpainFacts (IPC general del INE) del año de la medición (año del final del curso de egreso + años después), en euros del último año completo.
- Clasificación: campos de estudio CINE-F 2013 de 6 cifras (unos 130) y sus 10 ámbitos.

**Exclusiones y limitaciones.**
- La base de cotización no es el salario: tiene un mínimo y un tope (los sueldos por encima del tope no se ven) y solo cuenta a los asalariados. Las profesiones con muchos autónomos (fisioterapia, odontología, arquitectura, derecho) salen por debajo de lo que ganan.
- Los funcionarios del mutualismo administrativo (MUFACE, ISFAS, MUGEJU) que no cotizan al Régimen General pueden faltar en la afiliación.
- La tasa de afiliación cuenta a quien trabaja en el extranjero como no afiliado.
- Campos con pocos titulados pueden moverse mucho entre cohortes. Los puestos solo se calculan donde hay base y tasa a la vez.
- Mide titulados de grado; el máster no entra.

## 2. Meses de base de cotización que cuesta un grado

**Qué responde.** ¿Cuánto pesa la matrícula de un grado público frente a lo que gana después un titulado de esa comunidad?

**Fórmula** (tabla `universidad_precios`, columna `meses_bcm_grado`, solo grado, todas las ramas):

```
meses = 240 créditos × precio medio del crédito en primera matrícula (euros del curso)
        / (base media de cotización anual de los egresados de grado de las universidades
           de la comunidad, 4 años después de egresar, medida el mismo año natural / 12)
```

Precio del curso que acaba el año t y base medida en t (egresados en t − 4). Las dos cifras están en euros del mismo año, así que la inflación se cancela.

**Datos.** Estadística de Precios Públicos Universitarios (`PreciosPublicos/2024/Grado/PM_Grado_Rama_CA`, precio medio, media simple de las titulaciones de la comunidad) y base media de cotización por comunidad de la universidad (`AFIL/GRADO_BCM/px_afil_grado_bcm_rama_sexo_ca`). Años con las dos fuentes: 2017-2024 (la serie de afiliación a 4 años acaba en la cohorte 2019-20).

**Limitaciones.**
- Precio en primera matrícula sin bonificaciones (Andalucía y otras comunidades devuelven los créditos aprobados) ni becas: es el precio de lista.
- Grado de 240 créditos (4 años); los de 300 o 360 créditos (Medicina, Arquitectura...) cuestan más.
- La base es de los titulados de las universidades de la comunidad, que no siempre trabajan en ella.
- No incluye alojamiento, manutención ni libros.
- Sin la UNED (precio estatal) ni universidades privadas.
