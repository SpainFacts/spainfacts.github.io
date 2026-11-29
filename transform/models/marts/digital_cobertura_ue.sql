-- Cobertura de fibra hasta el hogar (FTTP), redes fijas de muy alta capacidad (VHCN) y 5G
-- en los países de la UE, % de hogares totales y de hogares en zonas rurales (Comisión
-- Europea, Década Digital / DESI). anio = año del dato (la edición DESI es el año siguiente).
with r as (
    select *,
        row_number() over (partition by indicador, geo, desglose, anio order by edicion desc) as n
    from {{ source('raw_digital', 'digital_desi') }}
    where desglose in ('total_pophh', 'hh_deg3')
)

select
    p.cod_pais,
    p.pais,
    cast(r.anio as integer) as anio,
    r.indicador,
    case r.indicador
        when 'desi_fttp' then 'Fibra hasta el hogar (FTTP)'
        when 'desi_vhcn' then 'Red fija de muy alta capacidad (VHCN)'
        when 'desi_5gcov' then 'Móvil 5G'
    end as indicador_nombre,
    case r.desglose when 'total_pophh' then 'Total' else 'Zonas rurales' end as zona,
    round(r.valor, 2) as cobertura_pct
from r
join {{ ref('paises_iso') }} p on p.eurostat = case r.geo when 'EU' then 'EU27_2020' else r.geo end
where r.n = 1
