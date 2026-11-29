-- Mujeres asesinadas por su pareja o expareja en España, por año, desde 2003
-- (Delegación del Gobierno contra la Violencia de Género, DGVG).
-- Fuentes: fichas estadísticas de víctimas mortales de la DGVG (2012 en adelante,
-- versión revisada más reciente de cada año; el año en curso es provisional) y
-- Boletín Estadístico Anual 2013 de la DGVG (2003-2011).
-- denuncia_previa_pct = víctimas con denuncia previa del agresor / víctimas × 100.
-- victimas_por_millon_mujeres: por millón de mujeres de 15 y más años. La población
-- de 15 y más años sale de los anexos de los boletines de la DGVG (padrón del INE);
-- para los años que no la traen se estima con la proporción de mujeres de 15 y más
-- años sobre el total de mujeres del año más cercano, aplicada a las mujeres del
-- padrón del INE de ese año (método en docs/elaboracion-propia/genero.md).
with fichas as (
    select
        anio,
        max(case when tipo = 'mujeres' and indicador = 'victimas_mortales' and nivel = 'pais' then valor end) as victimas_mortales,
        max(case when indicador = 'con_denuncia_previa' then valor end) as con_denuncia_previa,
        max(case when indicador = 'huerfanos_menores' then valor end) as huerfanos_menores,
        max(case when indicador = 'victimas_nacidas_extranjero' then valor end) as nacidas_extranjero,
        max(case when indicador = 'victimas_nacidas_espana' then valor end) as nacidas_espana,
        max(case when tipo = 'menores' and indicador = 'menores_victimas_mortales' then valor end) as menores_victimas_mortales,
        max(actualizacion) as ficha
    from {{ source('raw_genero', 'genero_vm_fichas') }}
    group by 1
),
historico as (
    select anio, victimas_mortales
    from {{ source('raw_genero', 'genero_vm_historico') }}
    where nivel = 'pais'
),
anios as (
    select anio from fichas union select anio from historico
),
m15 as (
    select anio, valor as mujeres_15
    from (
        select *, row_number() over (partition by anio order by boletin desc) as rn
        from {{ source('raw_genero', 'genero_bea_anexo') }}
        where nivel = 'pais' and indicador = 'mujeres_15'
    ) where rn = 1
),
mujeres as (
    select anio, poblacion as mujeres
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Mujeres'
),
ratio as (
    select m.anio, m.mujeres_15 / p.mujeres as ratio
    from m15 m join mujeres p on p.anio = m.anio
),
estimada as (
    select
        a.anio,
        coalesce(
            m.mujeres_15,
            (select r.ratio from ratio r order by abs(r.anio - a.anio), r.anio desc limit 1)
              * (select p.mujeres from mujeres p where p.anio <= a.anio order by p.anio desc limit 1)
        ) as mujeres_15,
        m.mujeres_15 is null as mujeres_15_estimada
    from anios a
    left join m15 m on m.anio = a.anio
)
select
    cast(a.anio as integer) as anio,
    cast(coalesce(f.victimas_mortales, h.victimas_mortales) as integer) as victimas_mortales,
    cast(f.con_denuncia_previa as integer) as con_denuncia_previa,
    100.0 * f.con_denuncia_previa / coalesce(f.victimas_mortales, h.victimas_mortales) as denuncia_previa_pct,
    cast(f.huerfanos_menores as integer) as huerfanos_menores,
    cast(f.menores_victimas_mortales as integer) as menores_victimas_mortales,
    cast(f.nacidas_extranjero as integer) as nacidas_extranjero,
    100.0 * f.nacidas_extranjero / nullif(f.nacidas_extranjero + f.nacidas_espana, 0) as nacidas_extranjero_pct,
    cast(sum(coalesce(f.victimas_mortales, h.victimas_mortales)) over (order by a.anio) as integer) as victimas_acumuladas,
    cast(round(e.mujeres_15) as bigint) as mujeres_15,
    e.mujeres_15_estimada,
    1e6 * coalesce(f.victimas_mortales, h.victimas_mortales) / e.mujeres_15 as victimas_por_millon_mujeres,
    a.anio = extract(year from current_date) as anio_incompleto,
    case when f.anio is not null then 'DGVG, ficha ' || f.ficha else 'DGVG, Boletín Estadístico Anual 2013' end as fuente
from anios a
left join fichas f on f.anio = a.anio
left join historico h on h.anio = a.anio
left join estimada e on e.anio = a.anio
where coalesce(f.victimas_mortales, h.victimas_mortales) is not null
