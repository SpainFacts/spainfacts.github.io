-- Productividad del trabajo y contabilidad del crecimiento por país y año (OCDE, base de
-- productividad DSD_PDB@DF_PDB, total de la economía).
--   pib_hora_usd_ppa: PIB por hora trabajada en dólares a paridad de poder adquisitivo corrientes.
--   pib_hora_pct_eeuu: el mismo dato en % del de Estados Unidos del mismo año.
--   pib_ocupado_usd_ppa: PIB por ocupado en dólares PPA corrientes.
--   pib_hab_usd_ppa: PIB por habitante en dólares PPA corrientes.
--   horas_ocupado: horas medias trabajadas al año por ocupado (OCDE; puede diferir de Eurostat).
--   crec_vab_hora_pct: crecimiento real del valor añadido por hora (%, año sobre año anterior).
--   aporte_capital_pp: aportación de la intensidad de capital (servicios del capital por hora)
--     a ese crecimiento, en puntos porcentuales; *_tic_pp / *_no_tic_pp, su desglose por activos
--     de tecnologías de la información (cuando la OCDE lo da).
--   aporte_ptf_pp: aportación de la productividad total de los factores (PTF, el residuo).
-- crec_vab_hora_pct ≈ aporte_capital_pp + aporte_ptf_pp (la OCDE no separa la cualificación).
with ancho as (
    select
        ref_area,
        cast(anio as integer) as anio,
        max(valor) filter (where medida = 'GDPHRS' and unidad = 'USD_PPP_H' and precios = 'V' and transformacion = 'N') as pib_hora_usd_ppa,
        max(valor) filter (where medida = 'GDPEMP' and unidad = 'USD_PPP_PS' and precios = 'V' and transformacion = 'N') as pib_ocupado_usd_ppa,
        max(valor) filter (where medida = 'GDPPOP' and unidad = 'USD_PPP_PS' and precios = 'V' and transformacion = 'N') as pib_hab_usd_ppa,
        max(valor) filter (where medida = 'HRSAV' and transformacion = 'N') as horas_ocupado,
        max(valor) filter (where medida = 'GVAHRS' and unidad = 'XDC_H' and precios = 'LR' and transformacion = 'GY') as crec_vab_hora_pct,
        max(valor) filter (where medida = 'KSERHRS_PCCONLP' and activo = '_T') as aporte_capital_pp,
        max(valor) filter (where medida = 'KSERHRS_PCCONLP' and activo = 'ICT') as aporte_capital_tic_pp,
        max(valor) filter (where medida = 'KSERHRS_PCCONLP' and activo = 'NICT') as aporte_capital_no_tic_pp,
        max(valor) filter (where medida = 'MFP_PCCONLP') as aporte_ptf_pp
    from {{ source('raw_productividad', 'productividad_ocde') }}
    group by 1, 2
),

eeuu as (
    select anio, pib_hora_usd_ppa as eeuu_hora from ancho where ref_area = 'USA'
)

select
    p.cod_pais,
    p.pais,
    a.anio,
    a.pib_hora_usd_ppa,
    100 * a.pib_hora_usd_ppa / nullif(u.eeuu_hora, 0) as pib_hora_pct_eeuu,
    a.pib_ocupado_usd_ppa,
    a.pib_hab_usd_ppa,
    a.horas_ocupado,
    a.crec_vab_hora_pct,
    a.aporte_capital_pp,
    a.aporte_capital_tic_pp,
    a.aporte_capital_no_tic_pp,
    a.aporte_ptf_pp
from ancho a
join {{ ref('paises_iso') }} p
  on p.iso3 = a.ref_area or (a.ref_area in ('EU27_2020', 'OECD') and p.cod_pais = a.ref_area)
left join eeuu u using (anio)
where coalesce(a.pib_hora_usd_ppa, a.pib_hab_usd_ppa, a.crec_vab_hora_pct, a.aporte_ptf_pp) is not null
order by p.cod_pais, a.anio
