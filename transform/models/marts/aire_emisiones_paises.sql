-- Emisiones totales de contaminantes atmosféricos por país y año (Eurostat env_air_emis,
-- total nacional para la evaluación del cumplimiento, NFR_TOT_NAT_C), en toneladas y kg
-- por habitante, su variación frente a 2005 (año de referencia de la Directiva (UE)
-- 2016/2284 de techos nacionales) y, para España, los compromisos de reducción de esa
-- directiva (seed aire_techos_nec; Real Decreto 818/2018): % de reducción frente a 2005
-- exigido en cada año de 2020 a 2029 y desde 2030.
with base as (
    select e.anio, p.cod_pais, p.pais, e.contaminante, e.toneladas
    from {{ source('raw_aire', 'aire_emisiones_paises') }} e
    join {{ ref('paises_iso') }} p on p.eurostat = e.geo
    where e.toneladas is not null
),

pob as (
    select cod_pais, anio, poblacion from {{ ref('poblacion_paises') }}
)

select
    b.cod_pais,
    b.pais,
    b.anio,
    b.contaminante as cod_contaminante,
    case b.contaminante
        when 'NOX' then 'Óxidos de nitrógeno (NOx)'
        when 'PM2_5' then 'Partículas finas (PM2,5)'
        when 'SOX' then 'Óxidos de azufre (SOx)'
        when 'NH3' then 'Amoniaco (NH3)'
        when 'NMVOC' then 'Compuestos orgánicos volátiles no metánicos (COVNM)'
    end as contaminante,
    b.toneladas,
    round(1000.0 * b.toneladas / p.poblacion, 3) as kg_hab,
    round(100.0 * (b.toneladas / b05.toneladas - 1), 1) as var_2005_pct,
    case when b.cod_pais = 'ES' then -n.compromiso_2020_pct end as compromiso_2020_pct,
    case when b.cod_pais = 'ES' then -n.compromiso_2030_pct end as compromiso_2030_pct
from base b
left join base b05 on b05.cod_pais = b.cod_pais and b05.contaminante = b.contaminante and b05.anio = 2005
left join pob p on p.cod_pais = b.cod_pais and p.anio = b.anio
left join {{ ref('aire_techos_nec') }} n on n.contaminante = b.contaminante
