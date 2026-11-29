-- Comercio internacional de servicios por tipo, país y año (Eurostat bop_its6_det,
-- balanza de pagos BPM6, frente al resto del mundo), desde 2010.
-- Exportaciones (ingresos, CRE) e importaciones (pagos, DEB) en millones de euros
-- corrientes y constantes (IPCA de cada país, deflactor_paises) y en euros constantes
-- por habitante. Partidas: S total; SD viajes (turismo: lo que gastan los visitantes
-- extranjeros); S_NO_TUR = total menos viajes; y los principales tipos.
with base as (
    select
        anio,
        geo,
        partida,
        sum(case when flujo = 'CRE' then valor_meur end) as exportaciones_meur,
        sum(case when flujo = 'DEB' then valor_meur end) as importaciones_meur
    from {{ source('raw_exterior', 'exterior_eurostat_servicios') }}
    group by 1, 2, 3
),

no_turismo as (
    select
        anio, geo, 'S_NO_TUR' as partida,
        max(exportaciones_meur) filter (where partida = 'S') - max(exportaciones_meur) filter (where partida = 'SD') as exportaciones_meur,
        max(importaciones_meur) filter (where partida = 'S') - max(importaciones_meur) filter (where partida = 'SD') as importaciones_meur
    from base
    group by 1, 2
),

todo as (
    select * from base
    union all
    select * from no_turismo
)

select
    t.anio,
    p.cod_pais,
    p.pais,
    t.partida,
    case t.partida
        when 'S' then 'Todos los servicios'
        when 'S_NO_TUR' then 'Servicios no turísticos'
        when 'SA' then 'Transformación de bienes de terceros'
        when 'SB' then 'Mantenimiento y reparación'
        when 'SC' then 'Transporte'
        when 'SD' then 'Viajes (turismo)'
        when 'SE' then 'Construcción'
        when 'SF' then 'Seguros y pensiones'
        when 'SG' then 'Servicios financieros'
        when 'SH' then 'Propiedad intelectual'
        when 'SI' then 'Telecomunicaciones, informática e información'
        when 'SJ' then 'Otros servicios empresariales (consultoría, ingeniería, publicidad...)'
        when 'SK' then 'Servicios personales, culturales y recreativos'
        when 'SL' then 'Bienes y servicios de las administraciones'
    end as partida_nombre,
    t.exportaciones_meur,
    t.importaciones_meur,
    t.exportaciones_meur - t.importaciones_meur as saldo_meur,
    t.exportaciones_meur * d.factor as exportaciones_meur_real,
    t.importaciones_meur * d.factor as importaciones_meur_real,
    t.exportaciones_meur * 1e6 * d.factor / pob.poblacion as exportaciones_eur_hab_real,
    100 * t.exportaciones_meur / nullif(max(t.exportaciones_meur) filter (where t.partida = 'S') over (partition by t.anio, t.geo), 0) as peso_export_pct,
    d.anio_base
from todo t
join {{ ref('paises_iso') }} p on p.eurostat = t.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = t.anio
left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = p.cod_pais and pob.anio = t.anio
where t.exportaciones_meur is not null or t.importaciones_meur is not null
order by p.cod_pais, t.partida, t.anio
