# Concentración y dependencias del comercio exterior

**Elaboración propia.** Ningún organismo publica, año a año y con el mismo método para varios países, cuánto se concentran las exportaciones de España en pocos clientes o en pocos productos, ni qué productos compra España casi en exclusiva a un solo país de fuera de la UE. SpainFacts los calcula con los datos de comercio de bienes de Eurostat (Comext). Se usan en la página [Socios comerciales e inversión extranjera](https://spainfacts.org/economia/socios-e-inversion-extranjera).

Código: ingesta en `ingestion/exterior.py` (recursos `exterior_comext_conc_socios`, `exterior_comext_conc_productos` y `exterior_comext_hs6_origen`) y modelos `transform/models/marts/exterior_concentracion.sql` y `exterior_dependencias.sql`.

## Fuente

Eurostat Comext, conjunto **DS-045409** («EU trade since 1988 by HS2-4-6 and CN8»), datos anuales en euros (`VALUE_IN_EUROS`), API JSON:
`https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&...`
Licencia: reutilización libre con cita de la fuente (aviso legal de la Comisión Europea, Decisión 2011/833/UE).

Es el comercio de bienes según el **concepto comunitario** de Eurostat (lo que cruza la frontera estadística de cada país). Las cifras de la Secretaría de Estado de Comercio (DataComex, concepto nacional) difieren algo, sobre todo en las importaciones que entran por otro país de la UE. No incluye servicios.

## 1. Índice de concentración de las exportaciones (Herfindahl-Hirschman)

Para cada país exportador *p* (España, Alemania, Francia, Italia, Portugal, Países Bajos, Polonia y Bélgica), año *t* y dimensión *d*:

- **Por destino:** exportaciones de *p* a cada país del mundo (códigos ISO2 de Comext; los agregados INT_EU, EXT_EU y de zona euro se descartan).
- **Por producto:** exportaciones de *p* al mundo (intra más extra UE) por **partida HS4** del Sistema Armonizado (unas 1.200 partidas).

Con *s_i* = exportaciones al destino (o del producto) *i* / exportaciones totales:

  **IHH = 10.000 × Σ s_i²**

Va de casi 0 (exportaciones muy repartidas) a 10.000 (un solo cliente o un solo producto). Como referencia de uso común (Departamento de Justicia de EE. UU. para mercados), menos de 1.500 es poco concentrado y más de 2.500, muy concentrado; aquí sirve sobre todo para comparar países y años.

**Número equivalente = 10.000 / IHH**: cuántos destinos (o productos) del mismo tamaño darían la misma concentración. Es más fácil de leer: «las exportaciones de España se reparten como si hubiera 12 clientes iguales».

Se guarda también el destino o producto con más peso y su cuota.

Limitaciones:
- El IHH por producto depende del nivel de detalle: con capítulos (2 cifras) sale mucho más alto que con partidas (4 cifras). Solo se comparan cifras del mismo nivel (HS4).
- Las exportaciones de los países con grandes puertos (Países Bajos, Bélgica) incluyen reexportaciones y mercancía en tránsito, y su concentración por destino no es del todo comparable.
- Los cambios de nomenclatura del Sistema Armonizado (2002, 2007, 2012, 2017, 2022) mueven algunas partidas; el efecto en el índice es pequeño.
- No incluye servicios (turismo, transporte, consultoría), que en España pesan mucho.

## 2. Productos dependientes de un solo proveedor de fuera de la UE

Para el último año completo *t* y cada **subpartida HS6** (unas 5.400):

1. Importación total de España del producto, de todo el mundo (UE incluida).
2. Primer proveedor extracomunitario: el país de `paises_iso` que no es de la UE-27 con más importaciones del producto. Se excluyen los códigos de país no especificado (QU-QZ), aguas internacionales (QP) y avituallamiento (QQ-QS).
3. El producto es **dependiente** si ese proveedor aporta **más del 50 %** de la importación total y la importación total es de **1 millón de euros o más** (para no contar productos sin peso económico).
4. `repetido_anio_anterior`: el mismo país superaba ya el 50 % en *t − 1* (dependencia persistente, no un pedido puntual).

Es un criterio más sencillo que el de la Comisión Europea en su análisis de dependencias estratégicas (que usa el índice de concentración de los proveedores, la parte extracomunitaria y la sustituibilidad con la producción de la UE), pero se puede repetir cada año y explicar en una frase. No mide si el producto es esencial, ni si se puede comprar a otro país o fabricar en España: un producto puede venir de China por precio aunque haya otros proveedores.

Limitaciones:
- El país de origen de Comext es el de **origen** de la mercancía en las importaciones extracomunitarias, pero el de **procedencia** en el comercio dentro de la UE: un producto chino que entra por Róterdam y llega a España desde los Países Bajos cuenta como importación desde los Países Bajos. Por eso la dependencia de proveedores de fuera de la UE está **infravalorada**.
- Eurostat solo publica la descripción de cada subpartida en inglés, francés y alemán. La tabla enseña la descripción en inglés y el capítulo en castellano (seed `exterior_capitulos_sa`).
- Los datos confidenciales (algunas subpartidas con pocos importadores) aparecen en códigos agregados y no se pueden atribuir a un país.

## Revisión

Se recalcula en cada carga (mensual). El año en curso no entra: Comext lo publica como año aunque esté incompleto.
