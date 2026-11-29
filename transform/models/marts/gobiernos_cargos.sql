-- Quién está HOY al frente de cada órgano (seed cargos_gobiernos, revisado a mano).
-- Contrato con el proyecto competencias: los nombres de columna no pueden cambiar y `organo`
-- se copia tal cual del seed (el consumidor empareja por nivel, cod, tipo y organo).
-- fuente_tipo: la mejor de las URL de `fuente` según su dominio (seed cargos_fuentes_dominios);
-- `prensa` solo cuando todas son de medios. Dominio sin clasificar: `otra`.
with urls as (
    select
        fuente,
        regexp_replace(
            lower(regexp_extract(trim(url), '^[A-Za-z]+://([^/:?#]+)', 1)), '^www\.', ''
        ) as dominio
    from (
        select distinct fuente, unnest(string_split(fuente, ';')) as url
        from {{ ref('cargos_gobiernos') }}
        where nullif(trim(fuente), '') is not null
    )
),

tipos as (
    select
        u.fuente,
        arg_min(
            coalesce(d.fuente_tipo, 'otra'),
            case coalesce(d.fuente_tipo, 'otra')
                when 'oficial' then 1
                when 'biblioteca_senado' then 2
                when 'wikipedia' then 3
                when 'otra' then 4
                else 5
            end
        ) as fuente_tipo
    from urls as u
    left join {{ ref('cargos_fuentes_dominios') }} as d
        on d.dominio = u.dominio
    group by u.fuente
)

select
    g.nivel,
    g.cod,
    case
        when g.nivel = 'insular' then g.cod
        else t.nombre
    end as nombre,
    g.tipo,
    g.institucion,
    g.organo,
    nullif(trim(g.titular), '') as titular,
    nullif(trim(g.partido), '') as partido,
    -- Solo fechas completas; «2023-07» o «2023» quedan en desde_texto.
    try_strptime(nullif(trim(g.desde), ''), '%Y-%m-%d')::date as desde,
    nullif(trim(g.desde), '') as desde_texto,
    -- Años en el cargo a la fecha de revisión (solo si se conoce el día del nombramiento).
    round(date_diff('day', try_strptime(nullif(trim(g.desde), ''), '%Y-%m-%d')::date,
                    cast(g.fecha_revision as date)) / 365.25, 1) as anios_en_cargo,
    nullif(trim(g.vicepresidencia), '') as vicepresidencia,
    nullif(trim(g.web), '') as web,
    g.fuente,
    cast(g.fecha_revision as date) as fecha_revision,
    coalesce(ft.fuente_tipo, 'otra') as fuente_tipo
from {{ ref('cargos_gobiernos') }} as g
left join tipos as ft
    on ft.fuente = g.fuente
left join {{ ref('territorios') }} as t
    on t.cod = g.cod
    and t.nivel = case g.nivel
        when 'estatal' then 'pais'
        when 'autonomico' then 'ccaa'
        when 'provincial' then 'provincia'
    end
order by
    case g.nivel when 'estatal' then 1 when 'autonomico' then 2 when 'provincial' then 3 else 4 end,
    g.cod,
    case g.tipo when 'presidencia' then 1 when 'ministerio' then 2 when 'consejeria' then 2 else 3 end
