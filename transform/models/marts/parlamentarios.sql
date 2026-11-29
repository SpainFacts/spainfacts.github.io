-- Diputados y senadores de la legislatura vigente, o de la última si las Cortes están disueltas.
-- Contrato con el proyecto competencias (data/huecos/encargos/competencias/contrato-spainfacts.md):
-- los nombres de columna no pueden cambiar.
with congreso as (
    select
        'congreso' as camara,
        cast(legislatura as integer) as legislatura,
        nombre,
        'electo' as procedencia,
        cod_prov,
        cast(null as varchar) as isla,
        cast(null as varchar) as cod_ccaa,
        formacion_electoral as candidatura,
        grupo,
        diputacion_permanente,
        vigente,
        disolucion,
        circunscripcion,
        fecha_alta,
        fecha_baja
    from {{ source('raw_cargos', 'cargos_parlamentarios_congreso') }}
),

-- Las dos cámaras se disuelven a la vez: la fecha del Senado es la del Congreso.
disolucion as (
    select max(disolucion) as disolucion from congreso
),

senado as (
    select
        'senado' as camara,
        s.legislatura,
        s.nombre,
        s.procedencia,
        s.cod_prov,
        s.isla,
        s.cod_ccaa,
        cast(null as varchar) as candidatura,
        s.grupo,
        cast(null as boolean) as diputacion_permanente,  -- el fichero no lo dice
        cast(null as boolean) as vigente,                -- el fichero no trae bajas
        d.disolucion,
        s.proced_lugar as circunscripcion,
        cast(null as date) as fecha_alta,
        cast(null as date) as fecha_baja
    from {{ ref('stg_cargos_senado') }} as s
    cross join disolucion as d
),

todos as (
    select * from congreso
    union all
    select * from senado
)

select
    t.camara,
    t.legislatura,
    t.nombre,
    t.procedencia,
    t.cod_prov,
    p.nombre as provincia,
    t.isla,
    t.cod_ccaa,
    c.nombre as ccaa,
    t.candidatura,
    t.grupo,
    t.diputacion_permanente,
    t.vigente,
    t.disolucion,
    t.circunscripcion,
    t.fecha_alta,
    t.fecha_baja
from todos as t
left join {{ ref('territorios') }} as p on p.nivel = 'provincia' and p.cod = t.cod_prov
left join {{ ref('territorios') }} as c on c.nivel = 'ccaa' and c.cod = t.cod_ccaa
order by t.camara, t.cod_prov nulls last, t.cod_ccaa, t.isla, t.nombre
