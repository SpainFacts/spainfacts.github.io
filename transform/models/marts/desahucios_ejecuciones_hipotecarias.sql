-- Ejecuciones hipotecarias iniciadas e inscritas en los Registros de la Propiedad, por año,
-- España y comunidades (INE, Estadística sobre Ejecuciones Hipotecarias, desde 2014).
--   viviendas                    viviendas con ejecución hipotecaria iniciada (tabla 10741)
--   viviendas_persona_fisica     de ellas, cuyo titular es una persona física
--   viviendas_persona_juridica   de una empresa u otra persona jurídica
--   fincas                       todas las fincas (rústicas, viviendas, solares, otras; 49281)
--   viviendas_habituales_pf      viviendas habituales de personas físicas (24468; solo España,
--                                suma de los cuatro trimestres; vacío si el año no está completo)
-- Una ejecución iniciada no es un desahucio: muchas acaban en acuerdo, dación en pago o
-- venta antes del lanzamiento. Tasas por 100.000 habitantes y por 1.000 hogares (viviendas
-- principales del Ministerio de Vivienda).
with tempus as (
    select
        tabla,
        cast(anio as integer) as anio,
        fk_periodo,
        trim(split_part(serie, '.', 1)) as territorio,
        trim(split_part(serie, '.', 2)) as categoria,
        trim(split_part(serie, '.', 3)) as categoria2,
        valor
    from {{ source('raw_desahucios', 'desahucios_ine_eh') }}
),

nombres as (
    select nombre_ine, cod_ccaa from {{ ref('ine_ccaa_nombres') }}
),

anual as (
    select
        n.cod_ccaa as cod,
        t.anio,
        max(t.valor) filter (where t.tabla = 10741 and t.categoria = 'Total') as viviendas,
        max(t.valor) filter (where t.tabla = 10741 and t.categoria = 'Persona física') as viviendas_persona_fisica,
        max(t.valor) filter (where t.tabla = 10741 and t.categoria = 'Persona jurídica') as viviendas_persona_juridica,
        max(t.valor) filter (where t.tabla = 49281 and t.categoria = 'Total fincas') as fincas
    from tempus t
    join nombres n on n.nombre_ine = t.territorio
    where t.tabla in (10741, 49281) and t.fk_periodo = 28
    group by n.cod_ccaa, t.anio
),

habituales as (
    select anio, count(*) as trimestres, sum(valor) as viviendas_habituales_pf
    from tempus
    where tabla = 24468 and categoria2 = 'Vivienda principal'
    group by anio
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa')
),

hogares as (
    select anio, nivel, cod, principales as hogares
    from {{ ref('parquevivienda_parque') }}
)

select
    case when a.cod = '00' then 'pais' else 'ccaa' end as nivel,
    a.cod,
    tr.nombre,
    tr.ruta,
    a.anio,
    a.viviendas,
    a.viviendas_persona_fisica,
    a.viviendas_persona_juridica,
    a.fincas,
    case when a.cod = '00' and h.trimestres = 4 then h.viviendas_habituales_pf end as viviendas_habituales_pf,
    p.poblacion,
    100000.0 * a.viviendas / p.poblacion as viviendas_por_100k_hab,
    100000.0 * a.viviendas_persona_fisica / p.poblacion as viviendas_persona_fisica_por_100k_hab,
    1000.0 * a.viviendas / ho.hogares as viviendas_por_1000_hogares,
    case when a.cod = '00' and h.trimestres = 4 then 100000.0 * h.viviendas_habituales_pf / p.poblacion end
        as viviendas_habituales_pf_por_100k_hab,
    100.0 * a.viviendas_persona_fisica / nullif(a.viviendas, 0) as persona_fisica_pct,
    a.cod || '-' || cast(a.anio as varchar) as clave
from anual a
join {{ ref('territorios') }} tr on tr.cod = a.cod and tr.nivel = case when a.cod = '00' then 'pais' else 'ccaa' end
left join pob p on p.cod = a.cod and p.nivel = tr.nivel and p.anio = least(a.anio, (select max(anio) from pob))
left join hogares ho on ho.cod = a.cod and ho.nivel = tr.nivel and ho.anio = a.anio
left join habituales h on h.anio = a.anio
where a.viviendas is not null
