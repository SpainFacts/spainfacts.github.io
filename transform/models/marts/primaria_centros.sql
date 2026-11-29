-- Centros de atención primaria por territorio (España, comunidad y provincia, códigos INE):
-- centros de salud, consultorios locales y zonas básicas de salud, en total y por 100.000
-- habitantes (padrón del último año disponible). Fuente: Ministerio de Sanidad, Catálogo de
-- Centros de Atención Primaria del SNS (último catálogo publicado; anio = año del catálogo).
-- Los nombres de provincia del catálogo se traducen a código INE comparándolos, sin tildes,
-- con los de mother.territorios (las dos partes de «Alicante/Alacant», «Araba/Álava»... y
-- «Palmas, Las» -> «Las Palmas»).
with c as (
    select
        cast(anio_catalogo as integer) as anio,
        provincia_catalogo,
        sum(centros) filter (where tipo_centro = 'CENTRO SALUD') as centros_salud,
        sum(centros) filter (where tipo_centro = 'CONSULTORIO LOCAL') as consultorios,
        sum(centros) as centros,
        max(zonas_basicas) as zonas_basicas
    from {{ source('raw_primaria', 'primaria_centros') }}
    group by 1, 2
),

claves as (
    select
        *,
        lower(strip_accents(trim(split_part(provincia_catalogo, '/', 1)))) as p1,
        lower(strip_accents(trim(split_part(provincia_catalogo, '/', 2)))) as p2
    from c
),

normal as (
    select *,
        case when p1 like '%, %' then split_part(p1, ', ', 2) || ' ' || split_part(p1, ', ', 1) else p1 end as n1
    from claves
),

prov as (
    select cod, cod_ccaa, lower(strip_accents(nombre)) as n
    from {{ ref('territorios') }} where nivel = 'provincia'
),

por_prov as (
    select n.anio, p.cod, p.cod_ccaa, n.centros_salud, n.consultorios, n.centros, n.zonas_basicas
    from normal n
    join prov p on p.n in (n.n1, n.p2)
),

niveles as (
    select anio, 'provincia' as nivel, cod, centros_salud, consultorios, centros, zonas_basicas from por_prov
    union all
    select anio, 'ccaa', cod_ccaa, sum(centros_salud), sum(consultorios), sum(centros), sum(zonas_basicas)
    from por_prov group by anio, cod_ccaa
    union all
    select anio, 'pais', '00', sum(centros_salud), sum(consultorios), sum(centros), sum(zonas_basicas)
    from por_prov group by anio
),

pob as (
    select nivel, cod, poblacion, cast(anio as integer) as anio_poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
    qualify row_number() over (partition by nivel, cod order by anio desc) = 1
)

select
    n.anio,
    n.nivel,
    n.cod,
    t.nombre,
    n.centros_salud,
    n.consultorios,
    n.centros,
    n.zonas_basicas,
    p.poblacion,
    p.anio_poblacion,
    1e5 * n.centros_salud / p.poblacion as centros_salud_por_100k_hab,
    1e5 * n.consultorios / p.poblacion as consultorios_por_100k_hab,
    p.poblacion / n.zonas_basicas as habitantes_por_zona_basica
from niveles n
join {{ ref('territorios') }} t on t.nivel = n.nivel and t.cod = n.cod
left join pob p on p.nivel = n.nivel and p.cod = n.cod
order by n.nivel, n.cod
