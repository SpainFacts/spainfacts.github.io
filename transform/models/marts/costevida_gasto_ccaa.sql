-- Gasto de los hogares por comunidad autónoma y grupo de gasto (Encuesta de
-- Presupuestos Familiares del INE, base 2016, tabla 73991), 2016-2025: gasto medio por
-- hogar y por persona en euros corrientes y constantes y peso de cada grupo. España es
-- la fila nivel = 'pais', cod = '00'. Incluye el alquiler imputado de las viviendas en
-- propiedad (en «Vivienda y energía»). El gasto en euros no descuenta las diferencias
-- de precios entre comunidades.
with crudo as (
    select
        cast(anio as integer) as anio,
        split_part(serie, '. ', 1) as territorio_ine,
        split_part(serie, '. ', 3) as medida,
        regexp_extract(serie, '^[^.]*\. Dato base\. [^.]*\. (.*)\.$', 1) as grupo,
        valor
    from {{ source('raw_costevida', 'costevida_epf_ccaa') }}
),

ancho as (
    select
        anio,
        territorio_ine,
        grupo,
        max(valor) filter (where medida = 'Gasto medio por hogar') as gasto_hogar_eur,
        max(valor) filter (where medida = 'Gasto medio por persona') as gasto_persona_eur,
        max(valor) filter (where medida = 'Distribución porcentual') as peso_pct
    from crudo
    group by anio, territorio_ine, grupo
),

cod as (
    select distinct nombre_ine, cod_ccaa from {{ ref('ine_ccaa_nombres') }}
)

select
    a.anio,
    case when c.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    c.cod_ccaa as cod,
    t.nombre,
    a.grupo,
    g.grupo_corto,
    g.orden,
    a.gasto_hogar_eur,
    a.gasto_persona_eur,
    a.gasto_hogar_eur * d.factor as gasto_hogar_eur_real,
    a.gasto_persona_eur * d.factor as gasto_persona_eur_real,
    d.anio_base,
    a.peso_pct
from ancho a
join cod c on c.nombre_ine = a.territorio_ine
join {{ ref('territorios') }} t
    on t.cod = c.cod_ccaa and t.nivel = case when c.cod_ccaa = '00' then 'pais' else 'ccaa' end
join {{ ref('stg_costevida_grupos_epf') }} g on g.grupo = a.grupo
left join {{ ref('deflactor') }} d on d.anio = a.anio
