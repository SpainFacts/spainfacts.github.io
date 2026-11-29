-- Serie larga del gasto militar y del comercio de armas por país, desde 1960 (Banco Mundial,
-- indicadores de desarrollo mundial; fuente original: SIPRI).
--   gasto_pib_pct: gasto militar en % del PIB (MS.MIL.XPND.GD.ZS). Definición del SIPRI, que
--     incluye fuerzas paramilitares preparadas para operaciones militares, pensiones militares,
--     operaciones de paz e I+D militar; no coincide exactamente con la OTAN;
--   gasto_pct_gasto_publico: gasto militar sobre el gasto de las administraciones (MS.MIL.XPND.ZS);
--   exportaciones_tiv_m / importaciones_tiv_m: millones de «valores indicadores de tendencia»
--     (TIV) del SIPRI, una medida del volumen de armas convencionales principales transferidas,
--     no de su precio de venta (MS.MIL.XPRT.KD, MS.MIL.MPRT.KD);
--   exportaciones_tiv_por_millon_hab: TIV por millón de habitantes (población del Banco Mundial).
-- Países con ISO2 y nombre de ref('paises_iso'); agregados: UE-27 (EU27_2020), OCDE y Mundo.
with b as (
    select
        iso3,
        cast(anio as integer) as anio,
        max(case when indicador = 'MS.MIL.XPND.GD.ZS' then valor end) as gasto_pib_pct,
        max(case when indicador = 'MS.MIL.XPND.ZS' then valor end) as gasto_pct_gasto_publico,
        max(case when indicador = 'MS.MIL.XPRT.KD' then valor end) / 1e6 as exportaciones_tiv_m,
        max(case when indicador = 'MS.MIL.MPRT.KD' then valor end) / 1e6 as importaciones_tiv_m,
        max(case when indicador = 'SP.POP.TOTL' then valor end) as poblacion
    from {{ source('raw_defensa', 'defensa_bancomundial') }}
    group by 1, 2
)

select
    i.cod_pais,
    i.pais,
    i.es_ue,
    i.es_agregado,
    o.cod_pais is not null as es_otan,
    b.anio,
    b.gasto_pib_pct,
    b.gasto_pct_gasto_publico,
    b.exportaciones_tiv_m,
    b.importaciones_tiv_m,
    b.exportaciones_tiv_m * 1e6 / nullif(b.poblacion, 0) as exportaciones_tiv_por_millon_hab,
    b.poblacion
from b
join {{ ref('paises_iso') }} i on i.iso3 = b.iso3
left join {{ ref('defensa_otan_paises') }} o on o.cod_pais = i.cod_pais and not o.es_agregado
where b.gasto_pib_pct is not null
   or b.exportaciones_tiv_m is not null
   or b.importaciones_tiv_m is not null
order by i.cod_pais, b.anio
