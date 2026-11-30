-- El Gobierno de Sánchez en cifras: recuentos del balance, por tema y para el total (tema =
-- 'Total', orden_tema = 0). Solo cuenta: no suma ni pondera indicadores en una nota global.
-- Columnas:
--   valorables       indicadores con sentido (subir o bajar es mejor) y dato al principio y al final
--   mejoran / empeoran / estables   según la columna evolucion de sanchez_indicadores
--   neutros          indicadores sin valoración
--   dato_corto       el último dato es anterior al año previo al final del mandato
--   ue_*             comparación con el cambio de la UE-27 en el mismo periodo (comparacion_ue)
--   previa_*         tendencia en un periodo igual de largo antes del mandato (evolucion_previa)
--   mejoran_y_mejoraban, empeoran_y_empeoraban: siguen la tendencia previa;
--   mejoran_y_empeoraban, empeoran_y_mejoraban: la invierten. Solo es un recuento: no dice por qué.
with i as (
    select * from {{ ref('sanchez_indicadores') }}
),

recuentos as (
    select
        coalesce(tema, 'Total') as tema,
        coalesce(orden_tema, 0) as orden_tema,
        count(*) as indicadores,
        count(*) filter (where evolucion in ('Mejora', 'Empeora', 'Estable')) as valorables,
        count(*) filter (where evolucion = 'Mejora') as mejoran,
        count(*) filter (where evolucion = 'Empeora') as empeoran,
        count(*) filter (where evolucion = 'Estable') as estables,
        count(*) filter (where sentido = 'neutro') as neutros,
        count(*) filter (where evolucion = 'Sin dato') as sin_dato,
        count(*) filter (where not cubre_mandato) as dato_corto,
        count(*) filter (where comparacion_ue is not null) as con_ue,
        count(*) filter (where comparacion_ue in ('Mejor que la UE', 'Peor que la UE', 'Similar a la UE')) as ue_valorables,
        count(*) filter (where comparacion_ue = 'Mejor que la UE') as ue_mejor,
        count(*) filter (where comparacion_ue = 'Peor que la UE') as ue_peor,
        count(*) filter (where comparacion_ue = 'Similar a la UE') as ue_similar,
        count(*) filter (where evolucion_previa in ('Mejoraba', 'Empeoraba', 'Estable')) as previa_valorables,
        count(*) filter (where evolucion_previa = 'Mejoraba') as previa_mejoraba,
        count(*) filter (where evolucion_previa = 'Empeoraba') as previa_empeoraba,
        count(*) filter (where evolucion_previa = 'Estable') as previa_estable,
        count(*) filter (where evolucion = 'Mejora' and evolucion_previa = 'Mejoraba') as mejoran_y_mejoraban,
        count(*) filter (where evolucion = 'Empeora' and evolucion_previa = 'Empeoraba') as empeoran_y_empeoraban,
        count(*) filter (where evolucion = 'Mejora' and evolucion_previa = 'Empeoraba') as mejoran_y_empeoraban,
        count(*) filter (where evolucion = 'Empeora' and evolucion_previa = 'Mejoraba') as empeoran_y_mejoraban,
        count(*) filter (where sentido = 'positivo') as sentido_positivo,
        count(*) filter (where sentido = 'negativo') as sentido_negativo,
        count(distinct fuente) as fuentes,
        min(anio_ultimo) as anio_ultimo_min,
        max(anio_ultimo) as anio_ultimo_max,
        max(anio_base) as anio_base
    from i
    group by grouping sets ((tema, orden_tema), ())
)

select
    r.*,
    m.presidente,
    m.fecha_inicio,
    m.fecha_fin
from recuentos r
cross join {{ ref('sanchez_mandato') }} m
order by r.orden_tema
