# Condiciones de trabajo: indicadores de elaboración propia

**Elaboración propia.** Página `/economia/condiciones-de-trabajo`. Ningún organismo publica tal cual estos tres indicadores; se calculan con cifras oficiales del Ministerio de Trabajo y Economía Social (anuarios de estadísticas) y del INE. Código: `ingestion/condiciones.py`, `transform/models/marts/condiciones_accidentes_territorio.sql`, `condiciones_accidentes_sector.sql` y `condiciones_convenios.sql`.

## 1. Mortalidad en el trabajo por 100.000 trabajadores desde 2018

El Ministerio publicaba hasta el anuario de 2017 el índice de incidencia de accidentes **mortales** en jornada por comunidad, provincia y sector. Desde 2018 publica el número de mortales y el índice de incidencia de **todos** los accidentes con baja en jornada, pero no la incidencia de los mortales.

- Población de referencia implícita: `trabajadores_cubiertos = accidentes_jornada / incidencia_por_100k × 100.000`. Es la población afiliada a la Seguridad Social con la contingencia de accidente de trabajo cubierta que usa el propio Ministerio como denominador (media anual).
- `mortales_por_100k = mortales_jornada / trabajadores_cubiertos × 100.000`.
- Hasta 2017 se usa la cifra publicada (`mortalidad_publicada = true`). En los años en que existen las dos (2013-2017) el cálculo propio y la cifra publicada coinciden salvo redondeos, porque el denominador es el mismo.
- Igual para los graves (`graves_por_100k`), que el Ministerio nunca publicó como tasa por territorio.

## 2. Índice de riesgo de morir en el trabajo (España = 100)

`indice_riesgo_mortal = media de 3 años de mortales_por_100k del territorio / media de 3 años de España × 100` (el año y los dos anteriores; por sector, frente al total de sectores).

- Se usa la media de 3 años porque en provincias y comunidades pequeñas los mortales de un año son pocos (de 0 a 10) y la tasa anual salta mucho. Sin 3 años con dato, el índice queda vacío.
- Mide el riesgo por trabajador, no el número de muertes: corrige el tamaño del territorio, pero **no** su estructura productiva. Una provincia con mucha construcción o agricultura tendrá un índice alto aunque cada sector sea igual de seguro que en el resto de España. Por eso la página enseña también el índice por sector.
- Solo accidentes **en jornada**. Los mortales in itinere (al ir o volver del trabajo) no entran, igual que en la incidencia oficial.
- Incluye los infartos y derrames en el trabajo, que la ley considera accidente de trabajo y son una parte grande de los mortales.
- El último año sale del **avance** del anuario y puede revisarse.

## 3. Poder de compra de los convenios (2008 = 100)

`ganancia_real_pct = ((1 + subida/100) / (1 + IPC/100) − 1) × 100` y `indice_poder_compra(año) = 100 × Π (1 + ganancia_real/100)` para los años 2009 a año.

- Subida: variación salarial media **revisada** de los convenios con efectos económicos en el año (incluye la cláusula de garantía salarial); si el anuario no la da (2013-2014), la **pactada**.
- IPC: variación de la media anual del IPC general del INE (`mother.deflactor.ipc_medio`). Los años incompletos no tienen IPC y no entran.
- Cifra del anuario más reciente que publica el año: la subida de un año se revisa al llegar convenios firmados más tarde. El último año es provisional.
- Limitaciones: es la subida **pactada en las tablas salariales** para los trabajadores cubiertos por convenios registrados, no el salario efectivo (que también cambia por antigüedad, horas, complementos o cambios de empleo). Los salarios efectivos están en `/economia/salarios`.

## Fuentes

- Ministerio de Trabajo y Economía Social, Anuario de Estadísticas: Accidentes de Trabajo (ATR), Enfermedades Profesionales (EPR), Convenios Colectivos (CCT) y Huelgas (HUE). https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm
- INE, Índice de Precios de Consumo.
