-- Activos no financieros de las administraciones públicas (S13): stock de capital neto (valor
-- de reposición menos el desgaste acumulado) a 31 de diciembre por tipo de activo, a precios
-- corrientes (Eurostat nama_10_nfa_bs, CP_MEUR). Para España hay detalle desde 2012 (la vivienda
-- pública, desde 1995) y no hay terrenos (N211N) para las AAPP: el valor del suelo público no
-- se publica. es_desglose marca los tipos que suman el capital fijo (N11N).
with base as (
    select anio, geo, activo, max(valor_meur) as valor_meur
    from {{ source('raw_balance', 'balance_eurostat_capital') }}
    where valor_meur is not null
    group by 1, 2, 3
),

nombres (activo, nombre, orden, es_desglose) as (
    values
        ('N11N', 'Capital fijo (total)', 0, false),
        ('N111N', 'Viviendas', 1, true),
        ('N112N', 'Edificios y otras construcciones', 2, false),
        ('N1121N', 'Edificios no residenciales', 3, true),
        ('N1122N', 'Infraestructuras y otras construcciones', 4, true),
        ('N11MN', 'Maquinaria, equipo y sistemas de armamento', 5, true),
        ('N115N', 'Recursos biológicos cultivados', 6, true),
        ('N117N', 'Propiedad intelectual (I+D, programas informáticos)', 7, true),
        ('N12N', 'Existencias', 8, false),
        ('N1ON', 'Capital fijo y existencias', 9, false),
        ('N211N', 'Terrenos', 10, false)
)

select
    r.anio,
    r.cod_pais,
    r.pais,
    r.es_ue,
    r.es_agregado,
    b.activo as cod_activo,
    n.nombre as activo,
    n.orden,
    n.es_desglose,
    b.valor_meur,
    b.valor_meur * r.factor as valor_meur_real,
    round(b.valor_meur * r.factor * 1e6 / r.poblacion, 0) as valor_eur_hab_real,
    round(100.0 * b.valor_meur / r.pib_meur, 2) as valor_pct_pib,
    r.anio_base
from base b
join nombres n on n.activo = b.activo
join {{ ref('stg_balance_paises') }} r on r.geo = b.geo and r.anio = b.anio
order by r.cod_pais, r.anio, n.orden
