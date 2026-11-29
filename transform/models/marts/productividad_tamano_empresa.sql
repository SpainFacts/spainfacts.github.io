-- Productividad aparente del trabajo por tamaño de empresa y país (Eurostat, estadísticas
-- estructurales de empresas sbs_sc_ovw, economía de mercado no financiera B-S_X_O_S94), 2021-último.
--   productividad_miles_eur: valor añadido por persona ocupada, miles de euros corrientes.
--   productividad_miles_eur_real: lo mismo en euros constantes del año base (IPCA del país,
--     deflactor_paises).
--   productividad_pct_total: productividad del tramo en % de la media de todas las empresas del país.
--   ocupados_pct / valor_anadido_pct: peso del tramo en el empleo y en el valor añadido del país.
with base as (
    select
        geo,
        cast(anio as integer) as anio,
        tamano,
        max(valor) filter (where indicador = 'LABPRY_TEUR') as productividad_miles_eur,
        max(valor) filter (where indicador = 'EMP_NR') as ocupados,
        max(valor) filter (where indicador = 'AV_MEUR') as valor_anadido_meur
    from {{ source('raw_productividad', 'productividad_sbs') }}
    group by 1, 2, 3
),

tot as (
    select geo, anio,
        productividad_miles_eur as prod_total, ocupados as ocup_total, valor_anadido_meur as vab_total
    from base where tamano = 'TOTAL'
),

etiquetas (tamano, tamano_nombre, orden) as (
    values
        ('0-9', 'De 0 a 9', 1), ('10-19', 'De 10 a 19', 2), ('20-49', 'De 20 a 49', 3),
        ('50-249', 'De 50 a 249', 4), ('GE250', '250 o más', 5), ('TOTAL', 'Total', 6)
)

select
    p.cod_pais,
    p.pais,
    b.anio,
    e.tamano_nombre as tamano,
    e.orden,
    b.productividad_miles_eur,
    b.productividad_miles_eur * d.factor as productividad_miles_eur_real,
    d.anio_base,
    100 * b.productividad_miles_eur / nullif(t.prod_total, 0) as productividad_pct_total,
    b.ocupados,
    100 * b.ocupados / nullif(t.ocup_total, 0) as ocupados_pct,
    b.valor_anadido_meur,
    100 * b.valor_anadido_meur / nullif(t.vab_total, 0) as valor_anadido_pct
from base b
join etiquetas e using (tamano)
join tot t using (geo, anio)
join {{ ref('paises_iso') }} p on p.eurostat = b.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = b.anio
where b.productividad_miles_eur is not null or b.ocupados is not null
order by p.cod_pais, b.anio, e.orden
