-- Importes de los cuadros del Tribunal de Cuentas con su concepto y ejercicio
-- (seed partidos_tcu_columnas) y el partido de cada formación (seed
-- partidos_formaciones). Las filas TOTAL se conservan con es_total = true.
with c as (
    select
        informe,
        cast(pagina as integer) as pagina,
        cast(columna as integer) as columna,
        cabecera,
        formacion,
        es_total,
        es_pct,
        valor,
        regexp_replace(
            trim(regexp_replace(upper(strip_accents(formacion)), '[^A-Z0-9]+', ' ', 'g')),
            ' [0-9]+$', ''
        ) as clave
    from {{ source('raw_partidos', 'partidos_tcu_cuadros') }}
    where not es_pct
),

mapa as (
    select * from {{ ref('partidos_tcu_columnas') }}
)

select
    c.informe,
    m.ejercicio as anio,
    m.concepto,
    c.es_total,
    c.formacion,
    c.clave,
    f.partido,
    f.familia,
    c.valor
from c
join mapa m
    on m.informe = c.informe
    and m.pagina = c.pagina
    and m.columna = c.columna
    and (m.cabecera_inicio is null or starts_with(c.cabecera, m.cabecera_inicio))
left join {{ ref('partidos_formaciones') }} f on f.clave = c.clave
-- filas «SUMA» (subtotales de 2007) y restos de nombres partidos que no son formaciones
where c.es_total or c.clave not in ('SUMA', 'PARLAMENTARIA')
