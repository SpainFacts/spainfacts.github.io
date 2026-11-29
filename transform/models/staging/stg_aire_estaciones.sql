-- Una fila por estación de calidad del aire española (código europeo ES1047A), con sus
-- atributos del año más reciente en que aparece (e-Reporting antes que AirBase).
--
-- Municipio: el código nacional de la estación tiene 8 cifras (provincia + municipio INE
-- + número de estación); sus 5 primeras son el código INE del municipio. En e-Reporting
-- va dentro del punto de muestreo (SP_50297029_8_8) y en AirBase es station_local_code.
-- Se acepta solo si el municipio existe en el padrón; si no, queda sin municipio.
-- Nombres: e-Reporting trae a veces caracteres rotos (U+FFFD); entonces se usa el de
-- AirBase sin el prefijo del código («ES0001R-SAN PABLO DE LOS MONTES»).
with er as (
    select
        cod_estacion, anio, estacion, tipo_estacion, zona, lat, lon, red,
        codigo_nacional, 1 as prioridad
    from {{ source('raw_aire', 'aire_ereporting') }}
),

ab as (
    select
        cod_estacion, anio,
        regexp_replace(estacion, '^[A-Z]{2}[0-9]{4}[A-Z]-', '') as estacion,
        tipo_estacion, zona, lat, lon, null as red,
        codigo_nacional, 2 as prioridad
    from {{ source('raw_aire', 'aire_airbase') }}
),

todo as (
    select * from er
    union all
    select * from ab
),

atributos as (
    select
        cod_estacion,
        arg_max(estacion, prioridad * -10000 + anio) filter (where estacion not like '%' || chr(65533) || '%') as estacion_limpia,
        arg_max(estacion, prioridad * -10000 + anio) as estacion_cualquiera,
        arg_max(tipo_estacion, prioridad * -10000 + anio) as tipo_estacion,
        arg_max(zona, prioridad * -10000 + anio) as zona,
        arg_max(lat, prioridad * -10000 + anio) as lat,
        arg_max(lon, prioridad * -10000 + anio) as lon,
        arg_max(red, anio) filter (where red is not null) as red,
        arg_max(codigo_nacional, prioridad * -10000 + anio) filter (where length(codigo_nacional) = 8) as codigo_nacional
    from todo
    group by cod_estacion
),

municipios as (
    select cod_mun, municipio, cod_prov, cod_ccaa
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
    qualify row_number() over (partition by cod_mun order by anio desc) = 1
)

select
    a.cod_estacion,
    -- nombre en mayúsculas en la fuente: se pasa a tipo título
    array_to_string(list_transform(
        string_split(lower(replace(coalesce(a.estacion_limpia, a.estacion_cualquiera), chr(65533), '?')), ' '),
        w -> upper(left(w, 1)) || substr(w, 2)
    ), ' ') as estacion,
    case lower(a.tipo_estacion)
        when 'traffic' then 'Tráfico'
        when 'background' then 'Fondo'
        when 'industrial' then 'Industrial'
        else a.tipo_estacion
    end as tipo_estacion,
    case
        when lower(a.zona) = 'urban' then 'Urbana'
        when lower(a.zona) = 'suburban' then 'Suburbana'
        when lower(a.zona) like 'rural%' then 'Rural'
        else a.zona
    end as zona,
    a.lat,
    a.lon,
    a.red,
    a.codigo_nacional,
    m.cod_mun,
    m.municipio,
    m.cod_prov,
    p.nombre as provincia,
    m.cod_ccaa,
    c.nombre as ccaa
from atributos a
left join municipios m on m.cod_mun = left(a.codigo_nacional, 5)
left join {{ ref('territorios') }} p on p.nivel = 'provincia' and p.cod = m.cod_prov
left join {{ ref('territorios') }} c on c.nivel = 'ccaa' and c.cod = m.cod_ccaa
