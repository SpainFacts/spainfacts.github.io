-- Interrupción voluntaria del embarazo en España y por comunidad autónoma de residencia de la
-- mujer (Ministerio de Sanidad, datos definitivos 2023 y 2024): tasa por 1.000 mujeres de 15 a
-- 44 años (tabla EV.2, 2014-2024; Ceuta y Melilla van juntas y no se publican), número de IVE y
-- porcentaje realizado en centros públicos (hospitalarios o extrahospitalarios).
-- centro_publico_pct es elaboración propia para las comunidades (tablas CA.2, 2023-2024); para
-- España sale de la tabla EV.4 (2014-2024). Cada PDF repite los años anteriores: se usa el más
-- reciente. Trampa: la EV.4 de 2024 escribe el total de 2018 como «95,917» (se corrige x1000).
with ultimo as (
    select *, row_number() over (partition by tabla, territorio, concepto, anio order by anio_pdf desc) as rn
    from {{ source('raw_habitos', 'habitos_ive') }}
    where valor is not null
),

v as (
    select u.tabla, n.cod_ccaa, u.concepto, u.anio,
        case when u.concepto = 'total_ive' and u.valor < 1000 and u.tabla = 'EV.4' then u.valor * 1000 else u.valor end as valor
    from ultimo u
    join {{ ref('habitos_ccaa_nombres') }} n on n.nombre_fuente = u.territorio
    where u.rn = 1
),

claves as (
    select distinct cod_ccaa, anio from v
),

datos as (
    select
        k.cod_ccaa,
        k.anio,
        max(valor) filter (where tabla = 'EV.2' and concepto = 'tasa_15_44') as tasa,
        coalesce(max(valor) filter (where tabla in ('CA.2', 'G.3') and concepto = 'total_ive'),
                 max(valor) filter (where tabla = 'EV.4' and concepto = 'total_ive')) as ive,
        max(valor) filter (where tabla in ('CA.2', 'G.3') and concepto = 'hospitalario_publico')
          + max(valor) filter (where tabla in ('CA.2', 'G.3') and concepto = 'extrahospitalario_publico') as ive_publico,
        max(valor) filter (where tabla = 'EV.4' and concepto = 'hospitalario_publico_pct')
          + max(valor) filter (where tabla = 'EV.4' and concepto = 'extrahospitalario_publico_pct') as publico_pct_ev4
    from claves k
    left join v on v.cod_ccaa = k.cod_ccaa and v.anio = k.anio
    group by k.cod_ccaa, k.anio
)

select
    cast(d.anio as integer) as anio,
    case when d.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    d.cod_ccaa as cod,
    t.nombre,
    d.tasa as ive_por_1000_mujeres_15_44,
    cast(d.ive as integer) as ive,
    cast(d.ive_publico as integer) as ive_centro_publico,
    round(coalesce(100.0 * d.ive_publico / nullif(d.ive, 0), d.publico_pct_ev4), 2) as centro_publico_pct
from datos d
join {{ ref('territorios') }} t
  on t.nivel = case when d.cod_ccaa = '00' then 'pais' else 'ccaa' end and t.cod = d.cod_ccaa
