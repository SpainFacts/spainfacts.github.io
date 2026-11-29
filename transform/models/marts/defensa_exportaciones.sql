-- Exportaciones realizadas de material de defensa por país de destino y año (Secretaría de
-- Estado de Comercio, informe anual). Solo los años en que los países leídos del informe suman
-- al menos el 95 % del total (ver ingestion/defensa.py); el total de todos los años está en
-- defensa_exportaciones_anual. El nombre del destino se casa con paises_iso (mayúsculas sin
-- acentos) o con el seed defensa_paises_comercio; los territorios que el informe separa
-- (Groenlandia, Gibraltar, Nueva Caledonia...) se suman a su país cuando el seed lo indica.
-- Cuota sobre el total del año del propio informe. Euros constantes con el IPC (ref deflactor).
with filas as (
    select
        cast(anio as integer) as anio,
        pais_destino,
        upper(trim(regexp_replace(strip_accents(pais_destino), '[^A-Za-z ]', ' ', 'g'))) as nombre_norm,
        valor_eur
    from {{ source('raw_defensa', 'defensa_exportaciones') }}
    where not es_total
),

nombres as (
    select cod_pais, upper(trim(regexp_replace(strip_accents(pais), '[^A-Za-z ]', ' ', 'g'))) as nombre_norm
    from {{ ref('paises_iso') }}
    where not es_agregado
),

casado as (
    select
        f.anio,
        coalesce(s.cod_pais, n.cod_pais) as cod_pais,
        f.valor_eur
    from filas f
    left join {{ ref('defensa_paises_comercio') }} s on regexp_replace(s.nombre_norm, '\s+', ' ', 'g') = regexp_replace(f.nombre_norm, '\s+', ' ', 'g')
    left join nombres n on regexp_replace(n.nombre_norm, '\s+', ' ', 'g') = regexp_replace(f.nombre_norm, '\s+', ' ', 'g')
),

totales as (
    select cast(anio as integer) as anio, max(valor_eur) as total_eur
    from {{ source('raw_defensa', 'defensa_exportaciones') }}
    where es_total
    group by 1
),

agregado as (
    select anio, cod_pais, sum(valor_eur) as valor_eur
    from casado
    where cod_pais <> 'XX'
    group by 1, 2
)

select
    a.cod_pais,
    i.pais,
    a.anio,
    i.es_ue,
    o.cod_pais is not null and a.anio >= o.anio_ingreso as es_otan,
    a.valor_eur / 1e6 as exportaciones_meur,
    a.valor_eur / 1e6 * d.factor as exportaciones_meur_real,
    100 * a.valor_eur / t.total_eur as cuota_pct,
    d.anio_base
from agregado a
join {{ ref('paises_iso') }} i on i.cod_pais = a.cod_pais
left join {{ ref('defensa_otan_paises') }} o on o.cod_pais = a.cod_pais and not o.es_agregado
left join totales t on t.anio = a.anio
left join {{ ref('deflactor') }} d on d.anio = a.anio
order by a.anio, a.valor_eur desc
