-- Gasto en defensa de los aliados de la OTAN, año a año desde 2014 (última edición de
-- «Defence Expenditure of NATO Countries»). Una fila por aliado o agregado y año.
--   gasto_pib_pct: gasto en defensa en % del PIB real (precios de 2021), Tabla 3;
--   gasto_hab_usd: gasto por habitante en dólares constantes de 2021, Tabla 6;
--   gasto_musd: gasto en millones de dólares constantes de 2021, Tabla 2;
--   variacion_real_pct: variación anual real, Tabla 3;
--   equipo/personal/infraestructura/otros_pct: reparto del gasto, Tablas 8a y 8b
--     (personal incluye pensiones; otros = operaciones y mantenimiento, otra I+D);
--   militares_miles: efectivos militares en tiempo de paz, Tabla 7;
--   poblacion: deducida de la OTAN (PIB real / PIB real por habitante), para que los
--     militares por 1.000 habitantes usen la misma población que el gasto por habitante;
--   puesto_pib: puesto entre los aliados con dato ese año (1 = el que más gasta en % del PIB).
-- Desde la edición 2026 la OTAN publica el «gasto básico» (core defence expenditure) del
-- compromiso de La Haya; la serie entera está revisada con esa definición.
with otan as (
    select
        o.pais_otan,
        cast(o.anio as integer) as anio,
        bool_or(o.es_estimacion) as es_estimacion,
        max(o.edicion) as edicion,
        max(case when o.hoja = 'Table 3' and o.bloque like '%Share of real GDP%' then o.valor end) as gasto_pib_pct,
        max(case when o.hoja = 'Table 3' and o.bloque like 'Annual real change%' then o.valor end) as variacion_real_pct,
        max(case when o.hoja = 'Table 2' and o.bloque like 'Constant 2021%' then o.valor end) as gasto_musd,
        max(case when o.hoja = 'Table 6' and o.bloque like '%per capita (US dollars)%' then o.valor end) as gasto_hab_usd,
        max(case when o.hoja = 'Table 6' and o.bloque like '%GDP per capita%' then o.valor end) as pib_hab_miles_usd,
        max(case when o.hoja = 'Table 5' and o.bloque like 'Constant 2021%' then o.valor end) as pib_musd,
        max(case when o.hoja = 'Table 7' then o.valor end) as militares_miles,
        max(case when o.hoja = 'Table 8a' and o.bloque like '%Equipment%' then o.valor end) as equipo_pct,
        max(case when o.hoja = 'Table 8a' and o.bloque like 'Personnel%' then o.valor end) as personal_pct,
        max(case when o.hoja = 'Table 8b' and o.bloque like '%Infrastructure%' then o.valor end) as infraestructura_pct,
        max(case when o.hoja = 'Table 8b' and o.bloque like 'Other%' then o.valor end) as otros_pct
    from {{ source('raw_defensa', 'defensa_otan') }} o
    group by 1, 2
),

con_pais as (
    select
        p.cod_pais,
        coalesce(i.pais, p.pais_agregado) as pais,
        p.es_agregado,
        p.anio_ingreso,
        not p.es_agregado and o.anio >= p.anio_ingreso and o.gasto_pib_pct is not null as en_clasificacion,
        o.*
    from otan o
    join {{ ref('defensa_otan_paises') }} p on p.pais_otan = o.pais_otan
    left join {{ ref('paises_iso') }} i on i.cod_pais = p.cod_pais
)

select
    cod_pais,
    pais,
    es_agregado,
    anio,
    es_estimacion,
    gasto_pib_pct,
    gasto_hab_usd,
    gasto_musd,
    variacion_real_pct,
    equipo_pct,
    personal_pct,
    infraestructura_pct,
    otros_pct,
    militares_miles,
    round(pib_musd / pib_hab_miles_usd * 1000) as poblacion,
    militares_miles * 1000 / (pib_musd / pib_hab_miles_usd * 1000) * 1000 as militares_por_1000_hab,
    gasto_pib_pct >= 2 as cumple_2pct,
    equipo_pct >= 20 as cumple_equipo_20pct,
    case when en_clasificacion then
        rank() over (partition by anio, en_clasificacion order by gasto_pib_pct desc)
    end as puesto_pib,
    count(case when en_clasificacion then 1 end) over (partition by anio) as aliados_con_dato,
    not es_agregado and anio >= anio_ingreso as es_aliado,
    anio_ingreso,
    edicion
from con_pais
order by cod_pais, anio
