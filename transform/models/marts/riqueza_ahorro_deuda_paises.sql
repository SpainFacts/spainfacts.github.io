-- Tasa de ahorro, deuda y activos financieros netos de los hogares (con las ISFLSH) en %
-- de su renta disponible bruta, por país y año (Eurostat nasa_10_ki).
--   tasa_ahorro_pct: ahorro bruto / (renta disponible bruta + ajuste por pensiones);
--   deuda_renta_pct: préstamos pendientes (AF4, pasivo) / esa misma renta;
--   activos_financieros_netos_renta_pct: activos financieros menos pasivos / renta.
-- Países con el seed paises_iso (código Eurostat); EA20 pasa a EA (zona euro). Fuera los
-- demás agregados.
with crudo as (
    select
        case when geo = 'EA20' then 'EA' else geo end as geo,
        cast(anio as integer) as anio,
        max(case when indicador = 'SRG_S14_S15' then valor end) as tasa_ahorro_pct,
        max(case when indicador = 'DIR_S14_S15' then valor end) as deuda_renta_pct,
        max(case when indicador = 'NFW_S14_S15' then valor end) as activos_financieros_netos_renta_pct
    from {{ source('raw_riqueza', 'riqueza_eurostat_anual') }}
    group by 1, 2
)

select
    p.cod_pais,
    p.pais,
    coalesce(p.es_ue, false) as es_miembro_ue,
    coalesce(p.es_agregado, false) as es_agregado,
    c.anio,
    c.tasa_ahorro_pct,
    c.deuda_renta_pct,
    c.activos_financieros_netos_renta_pct
from crudo c
join {{ ref('paises_iso') }} p on p.eurostat = c.geo
where not coalesce(p.es_agregado, false) or p.cod_pais in ('EU27_2020', 'EA')
order by p.cod_pais, c.anio
