-- Financiación definitiva de las comunidades autónomas de régimen común por año
-- (liquidación del sistema de la Ley 22/2009, Ministerio de Hacienda), desde 2009.
--
-- Escalones (todos en términos normativos, como los calcula Hacienda):
--   capacidad tributaria  = tributos cedidos sujetos a liquidación (IRPF, IVA, IIEE)
--                           + no sujetos (Patrimonio, Sucesiones, ITP-AJD, juego, tasas)
--   recursos del sistema  = capacidad tributaria + Fondo de Garantía + Fondo de Suficiencia
--   financiación total    = recursos del sistema + fondos de convergencia
--                           (Competitividad + Cooperación)
--   financiación homogénea = financiación total - competencias no homogéneas
--                           (las que no tienen todas las comunidades), la cifra
--                           comparable entre comunidades.
-- Por habitante ajustado: población ajustada oficial del sistema (cuadro 1.9.1).
-- Índice: media de las 15 comunidades = 100 (total / total de población).
-- Euros reales: main.deflactor (IPC INE), euros de anio_base.
with base as (
    select
        cast(l.anio as integer) as anio,
        l.cod_ccaa,
        t.nombre as ccaa,
        l.poblacion,
        l.poblacion_ajustada,
        l.tributos_sujetos_miles / 1000 as tributos_sujetos_meur,
        l.tributos_no_sujetos_miles / 1000 as tributos_no_sujetos_meur,
        l.capacidad_tributaria_miles / 1000 as capacidad_tributaria_meur,
        l.fondo_garantia_miles / 1000 as fondo_garantia_meur,
        l.fondo_suficiencia_miles / 1000 as fondo_suficiencia_meur,
        l.recursos_sistema_miles / 1000 as recursos_sistema_meur,
        l.fondo_competitividad_miles / 1000 as fondo_competitividad_meur,
        l.fondo_cooperacion_miles / 1000 as fondo_cooperacion_meur,
        l.fondos_convergencia_miles / 1000 as fondos_convergencia_meur,
        (l.recursos_sistema_miles + l.fondos_convergencia_miles) / 1000 as financiacion_total_meur,
        l.competencias_no_homogeneas_miles / 1000 as competencias_no_homogeneas_meur,
        (l.recursos_sistema_miles + l.fondos_convergencia_miles - l.competencias_no_homogeneas_miles) / 1000
            as financiacion_homogenea_meur,
        l.capacidad_fiscal_miles / 1000 as capacidad_fiscal_meur,
        d.factor,
        d.anio_base
    from {{ source('raw_financiacion', 'financiacion_liquidacion') }} as l
    left join {{ ref('territorios') }} as t
        on t.nivel = 'ccaa' and t.cod = l.cod_ccaa
    left join {{ ref('deflactor') }} as d
        on d.anio = cast(l.anio as integer)
),

medias as (
    select
        anio,
        sum(financiacion_homogenea_meur) / sum(poblacion_ajustada) as homog_aj,
        sum(financiacion_homogenea_meur) / sum(poblacion) as homog_hab,
        sum(capacidad_fiscal_meur) / sum(poblacion_ajustada) as capf_aj
    from base
    group by anio
)

select
    b.anio,
    b.cod_ccaa,
    b.ccaa,
    b.poblacion,
    b.poblacion_ajustada,
    round(100.0 * b.poblacion_ajustada / b.poblacion, 2) as poblacion_ajustada_pct,
    b.tributos_sujetos_meur,
    b.tributos_no_sujetos_meur,
    b.capacidad_tributaria_meur,
    b.fondo_garantia_meur,
    b.fondo_suficiencia_meur,
    b.recursos_sistema_meur,
    b.fondo_competitividad_meur,
    b.fondo_cooperacion_meur,
    b.fondos_convergencia_meur,
    b.financiacion_total_meur,
    b.competencias_no_homogeneas_meur,
    b.financiacion_homogenea_meur,
    b.capacidad_fiscal_meur,
    b.financiacion_total_meur * b.factor as financiacion_total_meur_real,
    -- Por habitante (padrón) y por habitante ajustado, euros reales
    1e6 * b.financiacion_total_meur * b.factor / b.poblacion as financiacion_total_eur_hab_real,
    1e6 * b.financiacion_homogenea_meur * b.factor / b.poblacion as financiacion_homogenea_eur_hab_real,
    1e6 * b.financiacion_homogenea_meur * b.factor / b.poblacion_ajustada as financiacion_homogenea_eur_hab_aj_real,
    1e6 * b.financiacion_homogenea_meur / b.poblacion_ajustada as financiacion_homogenea_eur_hab_aj,
    1e6 * b.capacidad_tributaria_meur * b.factor / b.poblacion_ajustada as capacidad_tributaria_eur_hab_aj_real,
    1e6 * b.fondo_garantia_meur * b.factor / b.poblacion_ajustada as fondo_garantia_eur_hab_aj_real,
    1e6 * b.fondo_suficiencia_meur * b.factor / b.poblacion_ajustada as fondo_suficiencia_eur_hab_aj_real,
    1e6 * b.fondos_convergencia_meur * b.factor / b.poblacion_ajustada as fondos_convergencia_eur_hab_aj_real,
    1e6 * b.competencias_no_homogeneas_meur * b.factor / b.poblacion_ajustada as competencias_no_homogeneas_eur_hab_aj_real,
    1e6 * b.capacidad_fiscal_meur * b.factor / b.poblacion_ajustada as capacidad_fiscal_eur_hab_aj_real,
    -- Lo que recibe por encima (o por debajo) de lo que aporta su capacidad fiscal
    1e6 * (b.financiacion_homogenea_meur - b.capacidad_fiscal_meur) * b.factor / b.poblacion_ajustada
        as diferencia_financiacion_capacidad_eur_hab_aj_real,
    -- Índices, media de las 15 comunidades = 100
    round(100 * (b.financiacion_homogenea_meur / b.poblacion_ajustada) / m.homog_aj, 2) as indice_hab_ajustado,
    round(100 * (b.financiacion_homogenea_meur / b.poblacion) / m.homog_hab, 2) as indice_hab,
    round(100 * (b.capacidad_fiscal_meur / b.poblacion_ajustada) / m.capf_aj, 2) as indice_capacidad_fiscal,
    b.anio_base,
    b.cod_ccaa || '-' || b.anio as clave
from base as b
join medias as m on m.anio = b.anio
