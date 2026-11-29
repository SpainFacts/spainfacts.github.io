-- Violencia de género por territorio (España, comunidad y provincia) y año:
-- víctimas mortales, denuncias, órdenes de protección, casos VioGén, dispositivos
-- telemáticos, ATENPRO y llamadas al 016, con tasas por mujeres de 15 y más años.
-- Fuentes (Delegación del Gobierno contra la Violencia de Género, DGVG):
--   * anexos territoriales de los Boletines Estadísticos Anuales 2013-2024; cuando
--     un boletín repite datos de un año anterior, vale el del boletín más reciente;
--   * fichas de víctimas mortales (España y comunidades, 2012 en adelante);
--   * Boletín Estadístico Anual 2013 (víctimas mortales por comunidad y provincia,
--     2003-2013).
-- Elaboración propia (docs/elaboracion-propia/genero.md):
--   denegadas_pct = denegadas / (adoptadas + denegadas) × 100;
--   denegadas_dif_espana_pp = denegadas_pct del territorio − el de España;
--   llamadas_016 del año = acumulado del boletín − acumulado del boletín anterior;
--   tasas por 10.000 (denuncias, órdenes, casos VioGén) y por millón (víctimas
--   mortales) de mujeres de 15 y más años, con la población que da cada boletín.
-- Las comunidades uniprovinciales se copian también a nivel provincia (macro).
with anexo as (
    select nivel, cod, indicador, anio, valor
    from (
        select *, row_number() over (partition by nivel, cod, indicador, anio order by boletin desc) as rn
        from {{ source('raw_genero', 'genero_bea_anexo') }}
    ) where rn = 1
),
fichas as (
    select nivel, cod, anio, valor as victimas_mortales
    from {{ source('raw_genero', 'genero_vm_fichas') }}
    where tipo = 'mujeres' and indicador = 'victimas_mortales'
),
historico as (
    select nivel, cod, anio, victimas_mortales
    from {{ source('raw_genero', 'genero_vm_historico') }}
),
victimas as (
    -- prioridad: ficha revisada > anexo del boletín > histórico 2003-2013
    select nivel, cod, anio, victimas_mortales from (
        select *, row_number() over (partition by nivel, cod, anio order by prioridad) as rn
        from (
            select nivel, cod, anio, victimas_mortales, 1 as prioridad from fichas
            union all
            select nivel, cod, anio, valor, 2 from anexo where indicador = 'victimas_mortales'
            union all
            select nivel, cod, anio, victimas_mortales, 3 from historico
        )
    ) where rn = 1
),
claves as (
    select distinct nivel, cod, anio from anexo where indicador <> 'llamadas_016_acumuladas'
    union
    select nivel, cod, anio from victimas
),
ancho as (
    select
        k.nivel, k.cod, k.anio,
        v.victimas_mortales,
        max(case when a.indicador = 'mujeres_15' then a.valor end) as mujeres_15,
        max(case when a.indicador = 'denuncias' then a.valor end) as denuncias,
        max(case when a.indicador = 'ordenes_incoadas' then a.valor end) as ordenes_incoadas,
        max(case when a.indicador = 'ordenes_adoptadas' then a.valor end) as ordenes_adoptadas,
        max(case when a.indicador = 'ordenes_denegadas' then a.valor end) as ordenes_denegadas,
        max(case when a.indicador = 'ordenes_inadmitidas' then a.valor end) as ordenes_inadmitidas,
        max(case when a.indicador = 'viogen_casos_activos' then a.valor end) as viogen_casos_activos,
        max(case when a.indicador = 'viogen_proteccion_policial' then a.valor end) as viogen_proteccion_policial,
        max(case when a.indicador = 'dispositivos_activos' then a.valor end) as dispositivos_activos,
        max(case when a.indicador = 'atenpro_activas' then a.valor end) as atenpro_activas,
        max(case when a.indicador = 'llamadas_016_acumuladas' then a.valor end) as llamadas_016_acumuladas
    from claves k
    left join victimas v on v.nivel = k.nivel and v.cod = k.cod and v.anio = k.anio
    left join anexo a on a.nivel = k.nivel and a.cod = k.cod and a.anio = k.anio
    group by 1, 2, 3, 4
),
llamadas as (
    select nivel, cod, anio, valor as llamadas_016_acumuladas,
        valor - lag(valor) over (partition by nivel, cod order by anio) as llamadas_016
    from anexo where indicador = 'llamadas_016_acumuladas'
),
con_tasas as (
    select
        a.*,
        l.llamadas_016_acumuladas as llamadas_acum,
        l.llamadas_016,
        100.0 * a.ordenes_denegadas / nullif(a.ordenes_adoptadas + a.ordenes_denegadas, 0) as denegadas_pct
    from ancho a
    left join llamadas l on l.nivel = a.nivel and l.cod = a.cod and l.anio = a.anio
)
, final as (
select
    c.nivel,
    c.cod,
    coalesce(t.nombre, case when c.nivel = 'pais' then 'España' end) as nombre,
    case when c.nivel = 'pais' then '00' when c.nivel = 'ccaa' then c.cod else t.cod_ccaa end as cod_ccaa,
    t.ruta,
    cast(c.anio as integer) as anio,
    cast(c.victimas_mortales as integer) as victimas_mortales,
    cast(c.mujeres_15 as bigint) as mujeres_15,
    cast(c.denuncias as integer) as denuncias,
    cast(c.ordenes_incoadas as integer) as ordenes_incoadas,
    cast(c.ordenes_adoptadas as integer) as ordenes_adoptadas,
    cast(c.ordenes_denegadas as integer) as ordenes_denegadas,
    cast(c.ordenes_inadmitidas as integer) as ordenes_inadmitidas,
    c.denegadas_pct,
    c.denegadas_pct - e.denegadas_pct as denegadas_dif_espana_pp,
    cast(c.viogen_casos_activos as integer) as viogen_casos_activos,
    cast(c.viogen_proteccion_policial as integer) as viogen_proteccion_policial,
    cast(c.dispositivos_activos as integer) as dispositivos_activos,
    cast(c.atenpro_activas as integer) as atenpro_activas,
    cast(c.llamadas_acum as bigint) as llamadas_016_acumuladas,
    cast(c.llamadas_016 as integer) as llamadas_016,
    1e4 * c.denuncias / nullif(c.mujeres_15, 0) as denuncias_por_10000_mujeres,
    1e4 * c.ordenes_incoadas / nullif(c.mujeres_15, 0) as ordenes_por_10000_mujeres,
    1e4 * c.viogen_casos_activos / nullif(c.mujeres_15, 0) as viogen_por_10000_mujeres,
    1e6 * c.victimas_mortales / nullif(c.mujeres_15, 0) as victimas_por_millon_mujeres
from con_tasas c
left join con_tasas e on e.nivel = 'pais' and e.anio = c.anio
left join {{ ref('territorios') }} t on t.nivel = c.nivel and t.cod = c.cod and c.nivel <> 'pais'
)
-- Comunidades de una sola provincia y Ceuta y Melilla: el anexo solo las da como comunidad.
{{ con_uniprovinciales('final', ['anio']) }}
