# Dependencia: el «limbo» y el tiempo de espera implícito

**Elaboración propia.** El IMSERSO publica cada mes cuántas personas están en la «lista de espera» de la dependencia (con derecho reconocido y sin prestación) y un tiempo medio de tramitación. Las dos cifras se quedan cortas. La lista de espera no cuenta a quien todavía no ha sido valorado, y el tiempo medio solo mide a quien ya tiene resolución, no a quien sigue esperando. SpainFacts calcula dos indicadores más con los mismos libros oficiales.

Código: ingesta en `ingestion/dependencia.py`, modelos `transform/models/marts/dependencia_mensual.sql` y `dependencia_gestion.sql`. Página: `/sociedad/dependencia-y-cuidados`.

## 1. El «limbo» de la dependencia

Personas que han pedido ayuda al sistema y todavía no la tienen asignada, al final de cada mes y por comunidad autónoma:

```
pendientes_valoracion = solicitudes en vigor − personas con resolución de grado
lista_espera          = personas con derecho − personas con prestación (con PIA)
limbo                 = pendientes_valoracion + lista_espera
limbo_ampliado        = limbo + personas con PIA sin prestación efectiva   (desde 2023)
limbo_por_1000_mayores = 1.000 × limbo / población de 65 y más (padrón INE)
```

- **Fuente.** Libros mensuales «estsisaad» del IMSERSO (hojas de solicitudes, resoluciones de grado, personas beneficiarias y prestaciones; desde 2023, hoja 12 de prestación efectiva). Serie mensual desde febrero de 2012.
- **Lista de espera.** Es la definición del IMSERSO; se ha comprobado que coincide con la fila «Lista de espera» de la hoja de evolución (EVO).
- **Pendientes de valoración.** Solicitudes y resoluciones de grado son existencias de expedientes en vigor (sin bajas ni fallecidos), así que la diferencia son las solicitudes vivas sin resolver. Incluye solicitudes recientes que aún están en plazo: no todo es retraso.
- **Limbo ampliado.** Desde 2023 el IMSERSO publica cuántas personas con PIA aprobado aún no reciben ninguna prestación efectiva. Una parte es por motivos ajenos a la administración (la persona rechaza el servicio, ingresa en un hospital…); el IMSERSO los separa y la página lo dice.
- **Por qué por 1.000 mayores.** La población de 65 y más es la que más usa el sistema, y su peso varía mucho entre comunidades. Las personas atendidas menores de 65 también entran en el numerador: el indicador compara el tamaño de la cola con la población mayor, no es una tasa de la población mayor.

## 2. Tiempo de espera implícito

El tiempo oficial (hoja 9 del informe) es la media de días entre la solicitud y la resolución **de las personas resueltas en los 12 meses anteriores**. Quien sigue esperando no cuenta. Si una comunidad atasca los expedientes viejos y solo resuelve los nuevos, su media sale baja.

Por la ley de Little (en una cola estable, el tiempo medio de espera es igual al número de personas en cola dividido por el ritmo al que salen de ella):

```
espera_implicita_valoracion_dias = 365 × pendientes_valoracion / primeras resoluciones de grado de los 12 meses anteriores
espera_implicita_pia_dias        = 365 × lista_espera          / primeras resoluciones de prestación de los 12 meses anteriores
espera_implicita_total_dias      = suma de las dos
```

El ritmo de resolución sale de la misma hoja 9 (número de primeras resoluciones de los 12 meses anteriores).

**Cómo leerlo.** Si el implícito es mucho mayor que el oficial, la cola crece más deprisa de lo que se resuelve o se resuelven antes los casos nuevos que los viejos. Si es menor, la cola se está vaciando, o el oficial recoge expedientes antiguos resueltos de golpe.

## Limitaciones

- La ley de Little supone una cola estable. Con la cola creciendo o vaciándose deprisa, el implícito es aproximado y se lee como orden de magnitud, no como cifra exacta.
- La hoja 9 cuenta solo la primera resolución de cada persona. Las revisiones de grado o de PIA no entran en el ritmo, pero sí pueden estar en la cola (una persona con grado revisado puede volver a la lista de espera). Esto infla un poco la espera implícita.
- Algunas comunidades (Andalucía, Aragón, Asturias, Canarias, Castilla y León, Madrid y País Vasco, según la nota del IMSERSO) resuelven el grado y la prestación a la vez. En ellas, la separación entre la espera de valoración y la de PIA no es comparable con el resto: se compara el total.
- Ceuta y Melilla salen juntas hasta 2022 y no entran en el detalle por comunidad de esos años.
- Los libros mensuales son provisionales y el IMSERSO los revisa. La serie usa el libro de cada mes tal como se publicó, no una revisión posterior.
- La serie del tiempo oficial y de la prestación efectiva empieza en 2023.

## Otros cálculos de la página

- **Aportación de las comunidades** = gasto en dependencia certificado por la comunidad − lo que abona la Administración General del Estado (nivel mínimo + nivel acordado), con el libro de financiación del IMSERSO. Incluye el copago de las personas usuarias, que el certificado no separa. En euros constantes con el IPC del INE.
- **Gasto por persona atendida** = gasto certificado real / personas con prestación en diciembre.
- **Convenios de cuidadoras por 100 prestaciones de cuidados familiares** = convenios especiales en alta / prestaciones económicas para cuidados en el entorno familiar del mismo mes.
- **Camas de cuidados de larga duración por 1.000 mayores** (Eurostat) = camas (hlth_rs_bdltc) / población de 65 y más (demo_pjanbroad).
