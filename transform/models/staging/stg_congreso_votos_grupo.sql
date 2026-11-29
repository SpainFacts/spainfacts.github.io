-- Voto de cada grupo parlamentario en cada votación del Pleno (legislaturas X-XV).
-- posicion: lo que votó la mayoría de los diputados del grupo que votaron
--   ('Sí', 'No', 'Abstención'; 'Dividido' si empatan las dos opciones más votadas;
--   'No vota' si ninguno votó). Las votaciones por asentimiento no tienen voto individual
--   y quedan fuera.
-- disciplina_pct: porcentaje de los diputados del grupo que votaron que lo hicieron como la
--   mayoría del grupo.
with g as (
    select
        r.legislatura,
        r.fecha,
        r.sesion,
        r.numero,
        cast(r.legislatura as varchar) || '-' || lpad(cast(r.sesion as varchar), 3, '0') || '-'
            || lpad(cast(r.numero as varchar), 3, '0') as id_votacion,
        trim(r.grupo_siglas) as grupo_siglas,
        sum(r.si) as si,
        sum(r.no) as no,
        sum(r.abst) as abst,
        sum(r.novota) as novota
    from {{ source('raw_congreso', 'congreso_votaciones_grupos') }} r
    where trim(r.grupo_siglas) not in ('?', '')
    group by all
)
select
    g.legislatura,
    g.fecha,
    g.id_votacion,
    g.grupo_siglas,
    s.grupo,
    s.siglas_familia,
    s.es_mixto,
    g.si,
    g.no,
    g.abst,
    g.novota,
    g.si + g.no + g.abst as votan,
    g.si + g.no + g.abst + g.novota as miembros,
    case
        when g.si + g.no + g.abst = 0 then 'No vota'
        when g.si > g.no and g.si > g.abst then 'Sí'
        when g.no > g.si and g.no > g.abst then 'No'
        when g.abst > g.si and g.abst > g.no then 'Abstención'
        else 'Dividido'
    end as posicion,
    case when g.si + g.no + g.abst > 0
        then 100.0 * greatest(g.si, g.no, g.abst) / (g.si + g.no + g.abst) end as disciplina_pct
from g
left join {{ ref('congreso_grupos') }} s
    on s.legislatura = g.legislatura and s.grupo_siglas = g.grupo_siglas
