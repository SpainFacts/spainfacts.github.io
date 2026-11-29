-- Elaboración propia: descomposición de la brecha de PIB por habitante (en PPS) de España con la
-- UE-27 y con Alemania, Francia, Italia y Portugal en cuatro factores multiplicativos, año a año.
-- Método completo en docs/elaboracion-propia/productividad.md.
--
--   PIB/hab = (PIB/horas) × (horas/ocupado) × (ocupados/población 15-64) × (población 15-64/población)
--
-- Con r_i = factor_i(España) / factor_i(referencia) y R = Π r_i = PIB/hab(España) / PIB/hab(ref):
--   log_puntos           = 100 · ln(r_i)                 (suman 100 · ln R)
--   contribucion_pp      = 100 · (R - 1) · ln(r_i) / ln(R) (suman exactamente brecha_pct)
-- Si ln(R) = 0 (sin brecha) se usa log_puntos. brecha_pct = 100 · (R - 1) con el PIB por habitante
-- que resulta del producto de los factores (coincide con nama_10_pc salvo redondeos de Eurostat;
-- brecha_oficial_pct es la de nama_10_pc para comprobarlo).
with f as (
    select
        cod_pais, pais, anio,
        productividad_hora_pps as f1,
        horas_ocupado as f2,
        ocupados_hab_pct / nullif(poblacion_15_64_pct, 0) as f3,
        poblacion_15_64_pct / 100 as f4,
        pib_hab_pps
    from {{ ref('productividad_paises') }}
    where productividad_hora_pps is not null and horas_ocupado is not null
      and ocupados_hab_pct is not null and poblacion_15_64_pct is not null
),

pares as (
    select
        e.anio,
        r.cod_pais as cod_pais_ref,
        r.pais as pais_ref,
        ln(e.f1 / r.f1) as l1,
        ln(e.f2 / r.f2) as l2,
        ln(e.f3 / r.f3) as l3,
        ln(e.f4 / r.f4) as l4,
        100 * (e.pib_hab_pps / r.pib_hab_pps - 1) as brecha_oficial_pct
    from f e
    join f r on r.anio = e.anio and r.cod_pais in ('EU27_2020', 'DE', 'FR', 'IT', 'PT')
    where e.cod_pais = 'ES'
),

tot as (
    select *, l1 + l2 + l3 + l4 as lt, 100 * (exp(l1 + l2 + l3 + l4) - 1) as brecha_pct
    from pares
),

largo as (
    select anio, cod_pais_ref, pais_ref, brecha_pct, brecha_oficial_pct, lt, 1 as orden,
        'Productividad por hora' as factor, l1 as l from tot
    union all
    select anio, cod_pais_ref, pais_ref, brecha_pct, brecha_oficial_pct, lt, 2,
        'Horas por ocupado', l2 from tot
    union all
    select anio, cod_pais_ref, pais_ref, brecha_pct, brecha_oficial_pct, lt, 3,
        'Tasa de empleo (15-64)', l3 from tot
    union all
    select anio, cod_pais_ref, pais_ref, brecha_pct, brecha_oficial_pct, lt, 4,
        'Peso de la población 15-64', l4 from tot
)

select
    anio,
    cod_pais_ref,
    pais_ref,
    orden,
    factor,
    case when abs(lt) < 1e-12 then 100 * l else brecha_pct * l / lt end as contribucion_pp,
    100 * l as log_puntos,
    brecha_pct,
    brecha_oficial_pct
from largo
order by cod_pais_ref, anio, orden
