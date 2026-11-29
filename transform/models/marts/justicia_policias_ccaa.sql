-- Efectivos policiales por comunidad autónoma y España (Boletín estadístico del personal al servicio
-- de las administraciones públicas, ya cargado en empleo_efectivos): Policía Nacional y Guardia
-- Civil (Estado) y policías autonómicas (Ertzaintza, Mossos d'Esquadra, Policía Foral de Navarra y
-- Policía Canaria). Las policías locales no se separan en el boletín (van con el personal de los
-- ayuntamientos) y no se incluyen. Por 100.000 habitantes con el padrón del 1 de enero del año.
-- Trampa: los servicios centrales de la Policía Nacional y la Guardia Civil cuentan en Madrid.
with e as (
    select
        fecha,
        cast(extract(year from fecha) as integer) as anio,
        cod_ccaa,
        case when sector = 'Policía Nacional y Guardia Civil' then 'Policía Nacional y Guardia Civil'
             else 'Policías autonómicas' end as cuerpo,
        sum(efectivos) as efectivos
    from {{ ref('empleo_efectivos') }}
    where (administracion = 'Estado' and sector = 'Policía Nacional y Guardia Civil')
       or (administracion = 'Comunidades autónomas' and sector = 'Policías autonómicas')
    group by 1, 2, 3, 4
),

niveles as (
    select fecha, anio, 'ccaa' as nivel, cod_ccaa as cod, cuerpo, efectivos from e where cod_ccaa is not null
    union all
    select fecha, anio, 'pais', '00', cuerpo, sum(efectivos) from e group by 1, 2, 3, 4, 5
),

con_total as (
    select * from niveles
    union all
    select fecha, anio, nivel, cod, 'Total', sum(efectivos) from niveles group by 1, 2, 3, 4, 5
),

pob as (
    select anio, nivel, cod, poblacion from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa')
)

select
    c.fecha,
    c.anio,
    c.nivel,
    c.cod,
    t.nombre,
    c.cuerpo,
    cast(c.efectivos as bigint) as efectivos,
    p.poblacion,
    100000.0 * c.efectivos / p.poblacion as efectivos_por_100k_hab
from con_total c
join {{ ref('territorios') }} t on t.nivel = c.nivel and t.cod = c.cod
left join pob p on p.nivel = c.nivel and p.cod = c.cod
    and p.anio = (select max(anio) from pob x where x.anio <= c.anio and x.nivel = c.nivel and x.cod = c.cod)
order by c.fecha, c.nivel, c.cod, c.cuerpo
