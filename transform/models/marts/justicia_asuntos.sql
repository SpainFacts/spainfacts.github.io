-- Actividad de los juzgados y tribunales por año, territorio y jurisdicción (CGPJ).
--   ingresados: asuntos que entran en el año; resueltos: los que se terminan;
--   en_tramite: pendientes al final del año; en_tramite_inicio: pendientes al final del año anterior.
-- Indicadores (definiciones del CGPJ, cocientes, no porcentajes):
--   tasa_resolucion = resueltos / ingresados (más de 1: se resuelve más de lo que entra)
--   tasa_pendencia  = en_tramite / resueltos
--   tasa_congestion = (en_tramite_inicio + ingresados) / resueltos
-- Elaboración propia: meses_espera = en_tramite / resueltos * 12, el tiempo que tardarían los
-- juzgados en terminar lo pendiente al ritmo de resolución del año (método en
-- docs/elaboracion-propia/justicia.md).
-- Territorios: España y comunidades según los 17 TSJ (el de Andalucía incluye Ceuta y Melilla,
-- así que su población suma las tres); provincias del fichero provincial (sin Ceuta ni Melilla).
-- España no incluye los órganos centrales (Tribunal Supremo, Audiencia Nacional...).
with raw as (
    select
        case when nivel = 'pais' then 'pais' when ambito = 'tsj' then 'ccaa' else 'provincia' end as nivel,
        cod,
        jurisdiccion,
        cast(anio as integer) as anio,
        indicador,
        valor
    from {{ source('raw_justicia', 'justicia_cgpj_asuntos') }}
    -- España solo una vez: la del fichero de los TSJ
    where not (ambito = 'provincia' and nivel = 'pais')
),

ancho as (
    select
        nivel, cod, jurisdiccion, anio,
        max(valor) filter (where indicador = 'ingresados') as ingresados,
        max(valor) filter (where indicador = 'resueltos') as resueltos,
        max(valor) filter (where indicador = 'en_tramite') as en_tramite
    from raw
    group by 1, 2, 3, 4
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa', 'provincia')
),

-- El TSJ de Andalucía cubre también Ceuta y Melilla
pob_tsj as (
    select anio, nivel, case when nivel = 'ccaa' and cod in ('18', '19') then '01' else cod end as cod, sum(poblacion) as poblacion
    from pob
    where nivel in ('pais', 'ccaa')
    group by 1, 2, 3
    union all
    select anio, nivel, cod, poblacion from pob where nivel = 'provincia'
),

con_inicio as (
    select
        a.*,
        lag(a.en_tramite) over (partition by a.nivel, a.cod, a.jurisdiccion order by a.anio) as en_tramite_inicio_lag,
        lag(a.anio) over (partition by a.nivel, a.cod, a.jurisdiccion order by a.anio) as anio_previo
    from ancho a
)

select
    c.anio,
    c.nivel,
    c.cod,
    t.nombre,
    c.jurisdiccion,
    cast(c.ingresados as bigint) as ingresados,
    cast(c.resueltos as bigint) as resueltos,
    cast(c.en_tramite as bigint) as en_tramite,
    cast(case when c.anio_previo = c.anio - 1 then c.en_tramite_inicio_lag end as bigint) as en_tramite_inicio,
    p.poblacion,
    1000.0 * c.ingresados / p.poblacion as ingresados_por_1000_hab,
    1000.0 * c.en_tramite / p.poblacion as en_tramite_por_1000_hab,
    c.resueltos / nullif(c.ingresados, 0) as tasa_resolucion,
    c.en_tramite / nullif(c.resueltos, 0) as tasa_pendencia,
    case when c.anio_previo = c.anio - 1 then (c.en_tramite_inicio_lag + c.ingresados) / nullif(c.resueltos, 0) end as tasa_congestion,
    12.0 * c.en_tramite / nullif(c.resueltos, 0) as meses_espera
from con_inicio c
join {{ ref('territorios') }} t on t.nivel = c.nivel and t.cod = c.cod
left join pob_tsj p on p.anio = c.anio and p.nivel = c.nivel and p.cod = c.cod
where c.ingresados is not null and c.resueltos is not null and c.en_tramite is not null
order by c.nivel, c.cod, c.jurisdiccion, c.anio
