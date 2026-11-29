# España en cifras: el estado del país en 50 datos

**Elaboración propia.** Ningún organismo publica un informe anual que reúna, con el mismo criterio, los datos básicos del país (población, empleo, precios, vivienda, cuentas públicas, salud, educación, seguridad, energía, movilidad e instituciones) y diga cuáles han mejorado y cuáles han empeorado. SpainFacts lo hace con las tablas oficiales que ya publica. Es el equivalente a *America in Facts* de USAFacts.

Página: `pages/analisis/espana-en-cifras.md` (y sus traducciones en `pages/en|ca|gl|eu/analisis/`).

Todo el cálculo es código abierto y se puede repetir:

| Pieza | Fichero |
|---|---|
| Catálogo de indicadores (a mano) | `transform/seeds/cifras_catalogo.csv` |
| Nombres en en, ca, gl, eu (a mano) | `transform/seeds/cifras_traducciones.csv` |
| Extracción de cada indicador | macro `transform/macros/cifras_extraer.sql` → `transform/models/staging/stg_cifras_valores.sql` |
| Serie ajustada y variaciones | `transform/models/marts/cifras_indicadores.sql` |
| Puesto en la UE | `transform/models/marts/cifras_europa.sql` |
| Último dato y clasificación | `transform/models/marts/cifras_ultimo.sql` |
| Textos en cinco idiomas | `transform/models/marts/cifras_textos.sql` |
| Pruebas | `transform/models/marts/schema_cifras.yml`, `transform/tests/cifras_claves_unicas.sql` |

No hay ingesta propia: todo sale de tablas ya publicadas en `mother.*`.

## Criterios de selección

1. **Medidas de referencia de cada área**, las que usan los propios organismos para resumirla (tasa de paro, esperanza de vida, deuda sobre el PIB, abandono escolar, emisiones por habitante...). Entre 4 y 6 por tema, 50 en total.
2. **Con serie oficial**: al menos siete años de datos y, si es posible, diez o más, para poder comparar con hace diez años.
3. **Ajustadas**: por habitante (o por 1.000 / 100.000), en porcentaje, en tasa o en euros constantes. Ninguna cifra absoluta que crezca solo porque crece la población o los precios. Las únicas magnitudes que no se dividen por la población son físicas o propias del indicador (grados de temperatura, días de espera, días de prórroga presupuestaria).
4. **Sin mirar el resultado**: se eligen antes de ver si mejoran o empeoran. El catálogo incluye indicadores que han empeorado (salario real, productividad relativa, espera para operarse, decretos-ley, corrupción percibida...) y que han mejorado (paro, abandono escolar, emisiones...).
5. **Comparables con la UE** cuando hay una tabla europea con la misma definición (24 de los 50).

El catálogo se puede ampliar a mano: cada fila dice de qué tabla sale el indicador y cómo se calcula. La lista de indicadores que faltan porque SpainFacts aún no tiene la tabla está en las notas de entrega del tema (`data/huecos/notas/cifras.md`).

## Cálculo

### 1. Valor anual bruto

Para cada fila del catálogo, la macro `cifras_extraer` genera:

```sql
SELECT '<indicador_id>', CAST(<anio_expr> AS INTEGER) AS anio, <valor_expr> AS valor_bruto
FROM <tabla>
WHERE <filtro>
GROUP BY 1, 2
HAVING <condicion_anio>
```

- `valor_expr` es un agregado: `avg(columna)` cuando la tabla ya es anual (una fila por año), la media de los trimestres o meses cuando es una tasa (paro, temporalidad, IPC), o una suma cuando es un flujo (viajeros, matriculaciones).
- `condicion_anio` exige el año completo en las tablas trimestrales o mensuales (`count(DISTINCT trim) = 4`, `count(DISTINCT mes) = 12`).

### 2. Ajuste por población e inflación

```
valor = valor_bruto × factor_deflactor(anio) [si deflactar] ÷ (población(anio) ÷ por_habitantes) [si por_habitantes]
```

- Población: residentes en España a 1 de enero (`poblacion_territorios`, INE).
- Deflactor: IPC medio anual del INE (`deflactor`), euros constantes del último año completo.
- La mayoría de los indicadores en euros ya vienen en euros constantes en su tabla de origen (columnas `_real`, con el mismo deflactor). El PIB por habitante usa el volumen encadenado de Eurostat reexpresado en euros del último año (deflactor del PIB). La deuda por habitante y el gasto sanitario usan el mismo deflactor del IPC.

### 3. Solo años completos

Se descartan los años posteriores al último año con IPC de los doce meses (`deflactor.meses = 12`). El año en curso nunca entra, aunque la tabla de origen ya tenga meses.

### 4. Variaciones

Para cada indicador y año:

- **1 año**: frente al dato del año anterior (si no lo hay, vacío).
- **5 años**: frente al dato más reciente con año ≤ `anio − 5`, siempre que no sea anterior a `anio − 7`.
- **10 años**: frente al dato más reciente con año ≤ `anio − 10`, siempre que no sea anterior a `anio − 12`. La holgura de dos años sirve para series que no son anuales (PISA cada tres años, elecciones generales).

Se publican la diferencia en la unidad del indicador (`dif_*`; en puntos si es un porcentaje) y la variación relativa (`var_*_pct` = 100 × (valor − referencia) ÷ |referencia|). El catálogo dice cuál enseña la página (`variacion`): **absoluta** para porcentajes, tasas, años o días; **relativa** para euros, índices y cifras por habitante que crecen con el tiempo.

### 5. Sentido

Cada indicador tiene un sentido fijo en el catálogo:

- **positivo**: subir es mejor (empleo, esperanza de vida, renta real, renovables...).
- **negativo**: subir es peor (paro, pobreza, deuda, emisiones, esperas, homicidios, decretos-ley...).
- **neutro**: subir o bajar no es en sí mejor ni peor, o depende de la situación: población, fecundidad, envejecimiento, población nacida fuera, inflación (lo deseable es estable en torno al 2 %), precio real de la vivienda (bueno para quien tiene casa, malo para quien la busca), gasto público por habitante, presión fiscal, población reclusa y número de turismos.

El criterio es el objetivo declarado de las políticas públicas o el consenso de los organismos que publican el dato (por ejemplo, la Estrategia Europea de Educación para el abandono escolar, los objetivos climáticos para emisiones y renovables, la OCDE y Eurostat para empleo y pobreza). Los casos discutibles se marcan como neutros.

### 6. Mejora, empeora o sin cambio claro (`evolucion_10`)

```
cambio_tipico = mediana(|valor(t) − valor(t−1)|)  sobre todas las observaciones consecutivas de la serie
si no hay dato de hace diez años              → «Sin serie de diez años»
si sentido = neutro                           → «Sin valoración»
si |dif_10| < cambio_tipico                   → «Estable» (sin cambio claro)
si (dif_10 > 0 y positivo) o (dif_10 < 0 y negativo) → «Mejora»
en otro caso                                   → «Empeora»
```

El umbral de «Estable» se adapta a cada indicador: un cambio de un punto es mucho en la esperanza de vida y poco en el paro juvenil. Si en diez años el indicador se ha movido menos de lo que suele moverse de un año al siguiente, no se cuenta ni como mejora ni como empeoramiento.

### 7. Puesto en la UE (`cifras_europa`)

- Valores de `internacional_europa` (Eurostat) o, para la corrupción percibida, de `transparencia_internacional` (Transparency International).
- Año: el último en que hay dato de España y de al menos 20 de los 27 Estados miembros.
- Puesto: 1 = el mejor según el sentido (el valor más bajo si el indicador es negativo; el más alto si es positivo). En los neutros, 1 = el valor más alto, sin que eso signifique mejor.
- «Tercio mejor» = puesto ≤ n/3; «tercio peor» = puesto > 2n/3 (solo indicadores con sentido).
- Se publican además la media de la UE-27 (si la fuente la da) y los valores de Alemania, Francia, Italia y Portugal.

## Exclusiones

- El año en curso (siempre incompleto).
- Años de la tabla de origen sin valor o con la población o el deflactor ausentes (por ejemplo, años anteriores a 1996 en los indicadores que se dividen por la población).
- Ningún indicador territorial: el informe es de España. Las comparaciones entre comunidades están en cada página temática enlazada.

## Limitaciones

- **Años distintos.** Cada indicador tiene su último año completo publicado (entre 2022 y 2025 en la primera edición); PISA y las elecciones generales no son anuales. La página enseña el año de cada dato.
- **Cifra nacional y europea.** El puesto en la UE se calcula con la cifra de Eurostat, que puede diferir algo de la nacional (otra revisión, otra definición: por ejemplo, la temporalidad de los asalariados de 15 a 64 años de Eurostat frente a la de todos los asalariados de la EPA, o la tasa de suicidio estandarizada por edad frente a la bruta del INE). En el PIB por habitante, el puesto europeo es en paridad de poder adquisitivo y la cifra nacional en euros constantes.
- **Rupturas de serie.** Algunas fuentes cambian de método (EPA 2021, ECV 2013, cambios de base del IPV y del IPC). Se usan las series enlazadas que dan los organismos; donde no las hay, el cambio a diez años puede recoger parte del cambio de método.
- **Criminalidad.** Las infracciones penales «conocidas» dependen de lo que se denuncia; su aumento desde 2015 se debe sobre todo a la ciberdelincuencia, que se cuenta aparte desde 2019.
- **Sentido.** La clasificación «mejora / empeora» simplifica: un indicador puede mejorar por malas razones (menos compraventas por una crisis) o empeorar por buenas. Por eso los casos dudosos son neutros y la página da siempre el dato y su serie, no solo la etiqueta.
- **No es un índice.** No se suman ni se ponderan los 50 indicadores en una nota global: los recuentos de mejoras y empeoramientos son solo recuentos.
