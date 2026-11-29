-- Cobertura de banda ancha de cada municipio en el último año publicado (una fila por
-- municipio), con la fibra y los 100 Mbps del primer año de la serie (2013) para comparar,
-- y los habitantes sin fibra y sin 100 Mbps (elaboración propia: habitantes x (1 - cobertura)).
with m as (
    select * from {{ ref('stg_digital_cobertura_mun') }}
),

ultimo as (select max(anio) as anio from m),
primero as (select min(anio) as anio from m),

u as (
    select
        cod_mun,
        any_value(municipio) as municipio,
        any_value(cod_prov) as cod_prov,
        any_value(cod_ccaa) as cod_ccaa,
        any_value(anio) as anio,
        any_value(poblacion) as poblacion,
        max(cobertura) filter (where tecnologia = 'ftth') as ftth,
        max(cobertura) filter (where tecnologia = 'hfc') as hfc,
        max(cobertura) filter (where tecnologia = 'mbps30') as mbps30,
        max(cobertura) filter (where tecnologia = 'mbps100') as mbps100,
        max(cobertura) filter (where tecnologia = 'gbps1') as gbps1,
        max(cobertura) filter (where tecnologia = 'movil_4g') as movil_4g,
        max(cobertura) filter (where tecnologia = 'movil_5g') as movil_5g
    from m
    where anio = (select anio from ultimo)
    group by cod_mun
),

p as (
    select
        cod_mun,
        any_value(anio) as anio,
        max(cobertura) filter (where tecnologia = 'ftth') as ftth,
        max(cobertura) filter (where tecnologia = 'mbps100') as mbps100
    from m
    where anio = (select anio from primero)
    group by cod_mun
)

select
    u.cod_mun,
    u.municipio,
    u.cod_prov,
    tp.nombre as provincia,
    u.cod_ccaa,
    tc.nombre as ccaa,
    u.anio,
    cast(u.poblacion as bigint) as poblacion,
    case
        when u.poblacion < 1000 then 'Menos de 1.000'
        when u.poblacion < 5000 then '1.000 a 4.999'
        when u.poblacion < 20000 then '5.000 a 19.999'
        when u.poblacion < 50000 then '20.000 a 49.999'
        else '50.000 o más'
    end as tramo,
    round(100 * u.ftth, 1) as ftth_pct,
    round(100 * u.hfc, 1) as hfc_pct,
    round(100 * u.mbps30, 1) as mbps30_pct,
    round(100 * u.mbps100, 1) as mbps100_pct,
    round(100 * u.gbps1, 1) as gbps1_pct,
    round(100 * u.movil_4g, 1) as movil_4g_pct,
    round(100 * u.movil_5g, 1) as movil_5g_pct,
    cast(round(u.poblacion * (1 - u.ftth)) as bigint) as poblacion_sin_ftth,
    cast(round(u.poblacion * (1 - u.mbps100)) as bigint) as poblacion_sin_100mbps,
    p.anio as anio_inicio,
    round(100 * p.ftth, 1) as ftth_inicio_pct,
    round(100 * p.mbps100, 1) as mbps100_inicio_pct,
    '/territorios/municipios?m=' || u.cod_mun as ruta
from u
left join p on p.cod_mun = u.cod_mun
left join {{ ref('territorios') }} tp on tp.nivel = 'provincia' and tp.cod = u.cod_prov
left join {{ ref('territorios') }} tc on tc.nivel = 'ccaa' and tc.cod = u.cod_ccaa
