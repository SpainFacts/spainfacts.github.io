-- España frente a los objetivos de gasto de la OTAN, año a año desde 2014 (elaboración propia).
-- Parte del gasto en defensa que España declara a la OTAN (Tabla 1, millones de euros
-- corrientes) y de su peso en el PIB (Tabla 3). El PIB implícito es gasto / (% del PIB / 100);
-- lo que faltaría (o sobraría) para el 2 % es (2 - % del PIB) / 100 x PIB implícito, y lo mismo
-- para el 3,5 % de La Haya. Se pasa a euros constantes (anio_base) con el IPC
-- (ref deflactor) y a euros por habitante con el padrón del INE (1 de enero; el último año sin
-- padrón usa el último disponible). Equipamiento, personal, infraestructura y otros salen de
-- aplicar el reparto de la OTAN (Tablas 8a y 8b) al gasto total.
-- Limitación: la OTAN calcula el % sobre el PIB real a precios de 2021 y nosotros lo aplicamos a
-- euros corrientes; la diferencia con el % calculado sobre el PIB nominal del INE es de décimas.
with otan as (
    select
        cast(anio as integer) as anio,
        bool_or(es_estimacion) as es_estimacion,
        max(case when hoja = 'Table 1' and bloque like '%Current prices%' then valor end) as gasto_meur,
        max(case when hoja = 'Table 3' and bloque like '%Share of real GDP%' then valor end) as gasto_pib_pct
    from {{ source('raw_defensa', 'defensa_otan') }}
    where pais_otan = 'Spain'
    group by 1
),

reparto as (
    select anio, equipo_pct, personal_pct, infraestructura_pct, otros_pct, militares_miles, puesto_pib, aliados_con_dato
    from {{ ref('defensa_gasto_paises') }}
    where cod_pais = 'ES'
),

pob as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
),

base as (
    select
        o.*,
        o.gasto_meur / (o.gasto_pib_pct / 100) as pib_meur,
        (select p.poblacion from pob p where p.anio <= o.anio order by p.anio desc limit 1) as poblacion,
        d.factor,
        d.anio_base
    from otan o
    left join {{ ref('deflactor') }} d on d.anio = o.anio
)

select
    b.anio,
    b.es_estimacion,
    b.gasto_pib_pct,
    b.gasto_meur,
    b.gasto_meur * b.factor as gasto_meur_real,
    b.gasto_meur * 1e6 / b.poblacion * b.factor as gasto_eur_hab_real,
    b.gasto_meur * 1e6 / b.poblacion as gasto_eur_hab,
    b.pib_meur,
    -- objetivo del 2 %: positivo = lo que falta; negativo = lo que sobra
    (2.0 - b.gasto_pib_pct) / 100 * b.pib_meur as brecha_2pct_meur,
    (2.0 - b.gasto_pib_pct) / 100 * b.pib_meur * b.factor as brecha_2pct_meur_real,
    (2.0 - b.gasto_pib_pct) / 100 * b.pib_meur * 1e6 / b.poblacion * b.factor as brecha_2pct_eur_hab_real,
    (3.5 - b.gasto_pib_pct) / 100 * b.pib_meur * b.factor as brecha_3_5pct_meur_real,
    (3.5 - b.gasto_pib_pct) / 100 * b.pib_meur * 1e6 / b.poblacion * b.factor as brecha_3_5pct_eur_hab_real,
    r.equipo_pct,
    r.personal_pct,
    r.infraestructura_pct,
    r.otros_pct,
    b.gasto_meur * 1e6 / b.poblacion * b.factor * r.equipo_pct / 100 as equipo_eur_hab_real,
    b.gasto_meur * 1e6 / b.poblacion * b.factor * r.personal_pct / 100 as personal_eur_hab_real,
    b.gasto_meur * 1e6 / b.poblacion * b.factor * r.infraestructura_pct / 100 as infraestructura_eur_hab_real,
    b.gasto_meur * 1e6 / b.poblacion * b.factor * r.otros_pct / 100 as otros_eur_hab_real,
    (20.0 - r.equipo_pct) / 100 * b.gasto_meur * b.factor as brecha_equipo_20pct_meur_real,
    r.militares_miles,
    r.militares_miles * 1e6 / b.poblacion as militares_por_1000_hab,
    r.puesto_pib,
    r.aliados_con_dato,
    b.poblacion,
    b.anio_base
from base b
left join reparto r on r.anio = b.anio
order by b.anio
