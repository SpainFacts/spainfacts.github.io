-- Uso de internet, compras en línea y relación con la administración por internet de las
-- personas de 16 a 74 años y hogares con internet, por comunidad autónoma (región NUTS 2 de
-- Eurostat, encuesta TIC en hogares) y España. Administración: I_IUGOV12 hasta 2021 e
-- I_IUGOV1 desde 2022.
with r as (
    select *,
        row_number() over (partition by indicador, geo, anio order by case when indic_is = 'I_IUGOV1' then 0 else 1 end) as n
    from {{ source('raw_digital', 'digital_eurostat_regiones') }}
    where valor is not null
)

select
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    cast(r.anio as integer) as anio,
    r.indicador,
    case r.indicador
        when 'uso_12m' then 'Usó internet en los últimos 12 meses'
        when 'uso_diario' then 'Usa internet a diario'
        when 'nunca' then 'Nunca ha usado internet'
        when 'compras_12m' then 'Compró por internet en los últimos 12 meses'
        when 'administracion' then 'Se relacionó con la administración por internet (12 meses)'
        when 'hogares_internet' then 'Hogares con acceso a internet'
    end as indicador_nombre,
    round(r.valor, 2) as valor_pct
from r
join {{ ref('digital_nuts2_ccaa') }} s on s.nuts2 = r.geo
join {{ ref('territorios') }} t on t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end and t.cod = s.cod_ccaa
where r.n = 1
