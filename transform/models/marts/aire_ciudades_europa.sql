-- Contaminación en las ciudades europeas (EEA, carga de enfermedad por ciudad, límite
-- municipal de la Urban Audit de Eurostat): concentración media de PM2.5 y NO2 ponderada
-- por población (de los mapas de concentración de la EEA, que combinan estaciones y
-- modelos) y muertes atribuibles por encima de la guía de la OMS de 2021, 2005-2023.
-- La EEA da el código de ciudad con un sufijo de versión («ES001C1», a veces «C2»): se
-- quita y se casa con ref('ciudades') (nombre en castellano, país y código INE del
-- municipio). Las ciudades que no están en ref('ciudades') (códigos 5xx de ediciones
-- antiguas de la Urban Audit) se quedan con el nombre de la EEA y sin código INE.
-- Fuera las «greater cities» (códigos K). Si una ciudad viene con dos sufijos, se queda
-- la fila con más población.
-- muertes_por_100k_afectados: por 100.000 personas de 30 años o más (la población a la
-- que se aplica la función de riesgo), tal como lo publica la EEA.
with base as (
    select
        regexp_replace(cod_ciudad, '[0-9]+$', '') as cod_ciudad,
        ciudad_eea,
        anio,
        contaminante,
        conc_ponderada,
        muertes,
        muertes_100k_afectados,
        poblacion_afectada
    from {{ source('raw_aire', 'aire_salud_ciudades') }}
    where contaminante in ('PM2.5', 'NO2') and agregacion = 'P1Y'
      and regexp_matches(cod_ciudad, '^[A-Z]{2}[0-9]{3}C[0-9]*$')
    qualify row_number() over (
        partition by regexp_replace(cod_ciudad, '[0-9]+$', ''), anio, contaminante
        order by poblacion_afectada desc nulls last
    ) = 1
)

select
    b.cod_ciudad,
    coalesce(c.ciudad, b.ciudad_eea) as ciudad,
    p.cod_pais,
    p.pais,
    p.cod_pais = 'ES' as es_espana,
    coalesce(c.es_capital, false) as es_capital,
    c.cod_mun,
    b.anio,
    b.contaminante,
    round(b.conc_ponderada, 1) as conc_ponderada_ugm3,
    b.muertes,
    b.muertes_100k_afectados as muertes_por_100k_afectados,
    b.poblacion_afectada
from base b
left join {{ ref('ciudades') }} c on c.cod_ciudad = b.cod_ciudad
join {{ ref('paises_iso') }} p on p.eurostat = left(b.cod_ciudad, 2)
