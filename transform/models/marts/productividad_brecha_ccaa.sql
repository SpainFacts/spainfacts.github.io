-- Elaboración propia: descomposición de la diferencia de PIB por habitante (PPS) de cada comunidad
-- autónoma con la media de España en cuatro factores multiplicativos, año a año (2000-último).
-- Mismo método que productividad_brecha (docs/elaboracion-propia/productividad.md):
--   PIB/hab = (PIB/horas) × (horas/ocupado) × (ocupados/población 15-64) × (población 15-64/población)
--   contribucion_pp = 100 · (R - 1) · ln(r_i) / ln(R); log_puntos = 100 · ln(r_i).
-- Los ocupados se cuentan por lugar de trabajo y la población por residencia: la tasa de empleo
-- recoge también los desplazamientos diarios entre comunidades (Madrid y las Castillas).
with f as (
    select
        nivel, cod, nombre, anio,
        productividad_hora_pps as f1,
        horas_ocupado as f2,
        ocupados_hab_pct / nullif(poblacion_15_64_pct, 0) as f3,
        poblacion_15_64_pct / 100 as f4
    from {{ ref('productividad_ccaa') }}
    where productividad_hora_pps is not null and horas_ocupado is not null
      and ocupados_hab_pct is not null and poblacion_15_64_pct is not null
),

pares as (
    select
        c.anio, c.cod as cod_ccaa, c.nombre as ccaa,
        ln(c.f1 / e.f1) as l1,
        ln(c.f2 / e.f2) as l2,
        ln(c.f3 / e.f3) as l3,
        ln(c.f4 / e.f4) as l4
    from f c
    join f e on e.anio = c.anio and e.nivel = 'pais'
    where c.nivel = 'ccaa'
),

tot as (
    select *, l1 + l2 + l3 + l4 as lt, 100 * (exp(l1 + l2 + l3 + l4) - 1) as brecha_pct
    from pares
),

largo as (
    select anio, cod_ccaa, ccaa, brecha_pct, lt, 1 as orden, 'Productividad por hora' as factor, l1 as l from tot
    union all
    select anio, cod_ccaa, ccaa, brecha_pct, lt, 2, 'Horas por ocupado', l2 from tot
    union all
    select anio, cod_ccaa, ccaa, brecha_pct, lt, 3, 'Tasa de empleo (15-64)', l3 from tot
    union all
    select anio, cod_ccaa, ccaa, brecha_pct, lt, 4, 'Peso de la población 15-64', l4 from tot
)

select
    anio,
    cod_ccaa,
    ccaa,
    orden,
    factor,
    case when abs(lt) < 1e-12 then 100 * l else brecha_pct * l / lt end as contribucion_pp,
    100 * l as log_puntos,
    brecha_pct
from largo
order by cod_ccaa, anio, orden
