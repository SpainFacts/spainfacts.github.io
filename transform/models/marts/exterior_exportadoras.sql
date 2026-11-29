-- Empresas que exportan bienes por país, tamaño y año (Eurostat ext_tec01, comercio
-- por características de las empresas, todas las actividades, exportaciones al mundo),
-- desde 2012. Número de empresas exportadoras, por 100.000 habitantes, valor exportado
-- (millones de euros corrientes) y peso de cada tamaño en el valor exportado.
-- tamano: Total, Menos de 10, De 10 a 49, De 50 a 249, 250 o más, Desconocido.
with base as (
    select
        anio, geo, tamano,
        max(valor) filter (where unidad = 'NR_ENT') as empresas,
        max(valor) filter (where unidad = 'THS_EUR') / 1000 as exportaciones_meur
    from {{ source('raw_exterior', 'exterior_eurostat_exportadoras') }}
    group by 1, 2, 3
)

select
    b.anio,
    p.cod_pais,
    p.pais,
    case b.tamano
        when 'TOTAL' then 'Total'
        when 'LT10' then 'Menos de 10 empleados'
        when '10-49' then 'De 10 a 49'
        when '50-249' then 'De 50 a 249'
        when 'GE250' then '250 o más'
        when 'UNK' then 'Desconocido'
        else b.tamano
    end as tamano,
    case b.tamano when 'TOTAL' then 0 when 'LT10' then 1 when '10-49' then 2 when '50-249' then 3
        when 'GE250' then 4 else 5 end as orden_tamano,
    b.empresas,
    100000 * b.empresas / pob.poblacion as empresas_por_100k_hab,
    b.exportaciones_meur,
    100 * b.exportaciones_meur / nullif(max(b.exportaciones_meur) filter (where b.tamano = 'TOTAL') over (partition by b.anio, b.geo), 0) as peso_export_pct
from base b
join {{ ref('paises_iso') }} p on p.eurostat = b.geo
left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = p.cod_pais and pob.anio = b.anio
where b.empresas is not null or b.exportaciones_meur is not null
order by p.cod_pais, b.anio, orden_tamano
