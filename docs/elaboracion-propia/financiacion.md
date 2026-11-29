# Financiación autonómica: etapas del sistema y distancia entre comunidades

**Elaboración propia** a partir de la liquidación definitiva del sistema de financiación de las comunidades autónomas de régimen común que publica cada año el Ministerio de Hacienda (Secretaría General de Financiación Autonómica y Local). Hacienda publica cada pieza del sistema por separado, pero no cómo cambia el orden de las comunidades al sumarlas ni la distancia en euros reales entre la mejor y la peor financiada.

Código: ingesta en `ingestion/financiacion.py`, modelos `transform/models/marts/financiacion_ccaa.sql`, `financiacion_etapas.sql` y `financiacion_brecha.sql`. Página: `/cuentas-publicas/financiacion-autonomica`.

## Datos de partida

Libros de cuadros de la liquidación (Excel desde 2015, PDF de 2009 a 2014), por comunidad y ejercicio, en miles de euros corrientes:

| Cuadro | Qué se toma |
|---|---|
| 1.9.1 | Población del padrón y **población ajustada** (unidades de necesidad): pondera población (30 %), superficie (1,8 %), dispersión (0,6 %), insularidad (0,6 %), población protegida por siete grupos de edad (38 %), mayores de 65 (8,5 %) y menores de 16 (20,5 %). |
| 1.9.3.4 | Recursos tributarios sujetos y no sujetos a liquidación en términos normativos. |
| 2.2.1 | Capacidad tributaria, transferencia del Fondo de Garantía, Fondo de Suficiencia Global y su suma (recursos del sistema). |
| 2.2.3 | Competencias no homogéneas y capacidad fiscal. |
| 2.1.3.3 y 3 | Fondo de Cooperación y Fondo de Competitividad. |

«Términos normativos» significa la recaudación que habría con la normativa estatal, sin las subidas o rebajas de impuestos que haya aprobado cada comunidad. Así se mide lo que el sistema da, no lo que cada gobierno decide recaudar de más o de menos.

## Indicadores

Todos por **habitante ajustado** y en **euros constantes** (IPC general del INE, `main.deflactor`, euros del último año completo).

**Etapas** (`financiacion_etapas`), acumulativas:

1. **Capacidad tributaria** = tributos cedidos sujetos + no sujetos a liquidación.
2. **+ Fondo de Garantía**: cada comunidad aporta el 75 % de sus tributos y el Estado añade una cantidad; el fondo se reparte por población ajustada. Es la pieza niveladora.
3. **+ Fondo de Suficiencia − competencias no homogéneas**: el Fondo de Suficiencia garantiza que nadie pierda frente al modelo anterior y paga además las competencias que solo tienen algunas comunidades (policía autonómica, prisiones, tráfico...). Se restan esas competencias en esta etapa para que, desde aquí, la cifra sea comparable entre comunidades. El resultado coincide con la «financiación homogénea» del cuadro 2.2.3 de Hacienda.
4. **+ Fondos de convergencia** (Competitividad y Cooperación) = financiación homogénea definitiva.

En cada etapa: euros por habitante ajustado, **índice** (media ponderada de las 15 comunidades = 100, es decir, total de recursos entre total de población ajustada) y **puesto** (1 = la mejor financiada).

**Distancia entre la mejor y la peor** (`financiacion_brecha`): para cada año, máximo menos mínimo de la etapa 4 y de la etapa 1, en euros reales por habitante ajustado y en %, y la desviación típica de los índices.

**Lo que recibe frente a lo que aporta** (`financiacion_ccaa.diferencia_financiacion_capacidad_eur_hab_aj_real`): financiación homogénea menos capacidad fiscal oficial (cuadro 2.2.2), por habitante ajustado. No suma cero: el Estado mete en el sistema recursos propios (su aportación al Fondo de Garantía, el Fondo de Suficiencia y los fondos de convergencia).

## Exclusiones

- **País Vasco y Navarra**: régimen foral, fuera del sistema. Su comparación solo existe en el Sistema de Cuentas Públicas Territorializadas (2011, 2012 y 2014), que se enseña aparte y no se mezcla con estas series.
- **Ceuta y Melilla**: no entran en la población ajustada ni en el Fondo de Garantía; solo reciben Fondo de Suficiencia y de Cooperación.

## Limitaciones

- **2009** es un año de transición (statu quo, recursos adicionales de la disposición transitoria primera de la Ley 22/2009, anticipos). No hay cuadro 2.2.1: el Fondo de Suficiencia de 2009 se calcula como diferencia entre los recursos totales del cuadro 3.2.3 y la capacidad tributaria más el Fondo de Garantía, e incluye por tanto esos recursos adicionales.
- **Hasta 2013** la liquidación conjunta da una sola columna de fondos de convergencia; el Fondo de Competitividad es esa cifra menos el de Cooperación (la compensación de la disposición adicional tercera ha sido cero).
- **Canarias**: el IGIC y los recursos del Régimen Económico y Fiscal quedan fuera del sistema. Su capacidad tributaria por habitante ajustado es la más baja con diferencia y no mide su recaudación real; su financiación final sí es comparable.
- **Financiación «a competencias homogéneas»**, no gasto: no incluye lo que cada comunidad recauda de más o de menos con su normativa, ni sus impuestos propios, ni fondos europeos, ni el Fondo de Compensación Interterritorial, ni los mecanismos extraordinarios de liquidez.
- **Población ajustada**: es la fórmula legal de 2009. Otros criterios de necesidad (los que propone la reforma en debate) darían otro orden.
- La liquidación de un año se publica unos dos años y medio después: el último ejercicio cerrado es el de la última liquidación publicada; el año en curso solo tiene entregas a cuenta.
