-- Pensiones no contributivas de la Seguridad Social (gestionadas por el IMSERSO y las
-- comunidades) por año, España, comunidad y provincia, desde 2013 (Anuario de
-- Estadísticas del Ministerio de Trabajo, cuadros PNC-12 y PNC-15). Una fila por año y territorio.
--   beneficiarios                media anual; _invalidez y _jubilacion por clase
--   mujeres_pct                  % de beneficiarias
--   pension_media_eur            importe mensual medio de la nómina / beneficiarios (euros/mes,
--                                se pagan 14 al año); _real en euros constantes del año base
--   beneficiarios_por_1000_hab   por 1.000 habitantes del padrón
-- Cada anuario trae dos años; si un año sale en dos anuarios se queda el más reciente.
with pnc as (
    select *,
        row_number() over (partition by anio, nivel, cod order by anuario desc) as rn
    from {{ source('raw_proteccion', 'proteccion_pnc_territorio') }}
),

pob as (
    select nivel, cod, anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
)

select
    cast(p.anio as integer) as anio,
    p.nivel,
    p.cod,
    t.nombre,
    round(p.beneficiarios) as beneficiarios,
    round(p.beneficiarios_invalidez) as beneficiarios_invalidez,
    round(p.beneficiarios_jubilacion) as beneficiarios_jubilacion,
    100 * p.beneficiarios_mujeres / nullif(p.beneficiarios, 0) as mujeres_pct,
    p.importe_mensual_eur / nullif(p.beneficiarios, 0) as pension_media_eur,
    p.importe_mensual_eur / nullif(p.beneficiarios, 0) * d.factor as pension_media_eur_real,
    d.anio_base,
    1000 * p.beneficiarios / pb.poblacion as beneficiarios_por_1000_hab,
    p.importe_mensual_eur
from pnc p
left join {{ ref('territorios') }} t on t.nivel = p.nivel and t.cod = p.cod
left join pob pb on pb.nivel = p.nivel and pb.cod = p.cod and pb.anio = p.anio
left join {{ ref('deflactor') }} d on d.anio = p.anio
where p.rn = 1
order by p.anio, p.nivel, p.cod
