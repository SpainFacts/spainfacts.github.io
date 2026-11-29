-- Beneficiarios de prestaciones por desempleo por España, comunidad y provincia
-- (Ministerio de Trabajo, PRD-7, último día del mes). Una fila por fecha y territorio:
-- diciembre de cada año desde 2015 y el último mes publicado (es_ultimo = true).
--   beneficiarios_por_1000_hab              con el padrón del año (o el último publicado)
--   beneficiarios_por_100_parados           elaboración propia: beneficiarios por cada 100
--                                           parados registrados del mismo mes (SEPE). No es la
--                                           tasa de cobertura oficial, que solo se publica para
--                                           España (ver proteccion_desempleo_anual)
--   asistencial_pct                         % de beneficiarios que cobran un subsidio
with prd as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cast(anio as integer) as anio,
        cast(mes as integer) as mes,
        nivel, cod,
        beneficiarios_total, contributivo_total, asistencial_total, rai,
        renta_agraria, subsidio_agrarios
    from {{ source('raw_proteccion', 'proteccion_desempleo_territorio') }}
),

pob as (
    select nivel, cod, anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
)

select
    p.fecha,
    p.anio,
    p.mes,
    p.fecha = (select max(fecha) from prd) as es_ultimo,
    p.nivel,
    p.cod,
    t.nombre,
    cast(p.beneficiarios_total as integer) as beneficiarios,
    cast(p.contributivo_total as integer) as contributiva,
    cast(p.asistencial_total as integer) as asistencial,
    cast(coalesce(p.renta_agraria, 0) + coalesce(p.subsidio_agrarios, 0) as integer) as agrarios,
    cast(p.rai as integer) as rai,
    100 * p.asistencial_total / nullif(p.beneficiarios_total, 0) as asistencial_pct,
    1000 * p.beneficiarios_total / pb.poblacion as beneficiarios_por_1000_hab,
    m.paro_registrado,
    100 * p.beneficiarios_total / nullif(m.paro_registrado, 0) as beneficiarios_por_100_parados
from prd p
left join {{ ref('territorios') }} t on t.nivel = p.nivel and t.cod = p.cod
left join pob pb on pb.nivel = p.nivel and pb.cod = p.cod
    and pb.anio = (select max(anio) from pob where anio <= p.anio)
left join {{ ref('mercado_paro_registrado') }} m on m.nivel = p.nivel and m.cod = p.cod and m.mes = p.fecha
order by p.fecha, p.nivel, p.cod
