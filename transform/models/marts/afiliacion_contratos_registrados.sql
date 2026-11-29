-- Contratos de trabajo registrados en el mes (SEPE, datos abiertos «Contratos por municipios»),
-- por España, comunidad y provincia (códigos INE), desde enero de 2006. Es el flujo de contratos
-- firmados, no el número de personas con contrato (una persona puede firmar varios en un mes).
--   contratos: total registrados; indefinidos_iniciales, convertidos (temporales pasados a
--     indefinidos), temporales: por tipo; indefinidos = iniciales + convertidos.
--   indefinidos_pct: indefinidos / contratos x 100. La reforma laboral (Real Decreto-ley
--     32/2021) se aplica a los contratos desde el 30 de marzo de 2022.
--   mujeres / hombres; agricultura, industria, construccion, servicios: contratos.
--   contratos_por_100_16_64: contratos del mes por cada 100 habitantes de 16 a 64 años.
--   celdas_ocultas: número de cifras «<5» del CSV municipal (cuentan como 2 cada una).
-- OJO: el CSV de 2013 del SEPE solo trae de enero a abril; los meses que faltan no tienen fila.
-- Se quitan los meses incompletos (macro solo_meses_completos: menos del 80 % de las filas de un
-- mes normal).
with prov as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cod_prov,
        contratos,
        indefinidos_iniciales_hombres + indefinidos_iniciales_mujeres as indefinidos_iniciales,
        convertidos_hombres + convertidos_mujeres as convertidos,
        temporales_hombres + temporales_mujeres as temporales,
        indefinidos_iniciales_mujeres + convertidos_mujeres + temporales_mujeres as mujeres,
        indefinidos_iniciales_hombres + convertidos_hombres + temporales_hombres as hombres,
        agricultura,
        industria,
        construccion,
        servicios,
        celdas_ocultas
    from {{ source('raw_afiliacion', 'afiliacion_sepe_contratos') }}
),

pob as (
    select cast(anio as integer) as anio, cod_prov, sum(poblacion) as poblacion_16_64
    from {{ source('raw', 'ine_poblacion_provincias') }}
    where sexo = 'Total' and edad between 16 and 64 and cod_prov is not null
    group by 1, 2
),

base as (
    select p.*, tp.cod_ccaa, b.poblacion_16_64
    from prov p
    join {{ ref('territorios_provincias') }} tp on tp.cod_prov = p.cod_prov
    left join pob b on b.cod_prov = p.cod_prov
        and b.anio = greatest(least(year(p.fecha), (select max(anio) from pob)), (select min(anio) from pob))
),

completos as (
    with base_meses as (select * from base)
    {{ solo_meses_completos('base_meses', 'fecha') }}
),

niveles as (
    select 'provincia' as nivel, cod_prov as cod, fecha, contratos, indefinidos_iniciales, convertidos, temporales,
        mujeres, hombres, agricultura, industria, construccion, servicios, celdas_ocultas, poblacion_16_64
    from completos
    union all
    select 'ccaa', cod_ccaa, fecha, sum(contratos), sum(indefinidos_iniciales), sum(convertidos), sum(temporales),
        sum(mujeres), sum(hombres), sum(agricultura), sum(industria), sum(construccion), sum(servicios),
        sum(celdas_ocultas), sum(poblacion_16_64)
    from completos
    group by cod_ccaa, fecha
    union all
    select 'pais', '00', fecha, sum(contratos), sum(indefinidos_iniciales), sum(convertidos), sum(temporales),
        sum(mujeres), sum(hombres), sum(agricultura), sum(industria), sum(construccion), sum(servicios),
        sum(celdas_ocultas), sum(poblacion_16_64)
    from completos
    group by fecha
)

select
    n.nivel,
    n.cod,
    t.nombre,
    n.fecha,
    year(n.fecha) as anio,
    month(n.fecha) as mes,
    cast(n.contratos as bigint) as contratos,
    cast(n.indefinidos_iniciales + n.convertidos as bigint) as indefinidos,
    cast(n.indefinidos_iniciales as bigint) as indefinidos_iniciales,
    cast(n.convertidos as bigint) as convertidos,
    cast(n.temporales as bigint) as temporales,
    100.0 * (n.indefinidos_iniciales + n.convertidos) / nullif(n.contratos, 0) as indefinidos_pct,
    cast(n.mujeres as bigint) as mujeres,
    cast(n.hombres as bigint) as hombres,
    cast(n.agricultura as bigint) as agricultura,
    cast(n.industria as bigint) as industria,
    cast(n.construccion as bigint) as construccion,
    cast(n.servicios as bigint) as servicios,
    100.0 * n.contratos / n.poblacion_16_64 as contratos_por_100_16_64,
    cast(n.celdas_ocultas as bigint) as celdas_ocultas
from niveles n
join {{ ref('territorios') }} t on t.nivel = n.nivel and t.cod = n.cod
order by n.nivel, n.cod, n.fecha
