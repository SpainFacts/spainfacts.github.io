-- Viviendas vacías y de uso esporádico según el consumo eléctrico (INE, Censo de
-- Población y Viviendas 2021, tabla 59531, referencia 1 de enero de 2021) en España,
-- comunidades, provincias y los municipios que publica el INE uno a uno (unos 3.140;
-- los pequeños van sumados en «Resto de <provincia>», que no se publica aquí).
-- Definiciones del INE: vacía = sin contrato de suministro eléctrico o con un consumo
-- anual inferior al de una vivienda media del municipio ocupada un mes; bajo consumo =
-- consumo muy bajo que no llega a uso esporádico; uso esporádico = 251-750 kWh al año.
-- Las tres categorías son excluyentes. Para España, comunidades y provincias se añade
-- el % de vacías del Censo 2011 (tabla 3457), medido con otro método (recorrido de
-- campo), no comparable al pie de la letra. Población: padrón a 1 de enero de 2021.
with consumo as (
    select nivel, cod,
        max(valor) filter (where medida = 'Viviendas totales') as viviendas,
        max(valor) filter (where medida = 'Viviendas vacías') as vacias,
        max(valor) filter (where medida = 'Viviendas con bajo consumo') as bajo_consumo,
        max(valor) filter (where medida = 'Viviendas de uso esporádico') as esporadicas,
        max(valor) filter (where medida = 'Mediana consumo anual') as mediana_consumo_kwh,
        max(cod_ccaa) as cod_ccaa_raw,
        max(nombre) as nombre_raw
    from {{ source('raw_parquevivienda', 'parquevivienda_censo2021_consumo') }}
    group by all
),

c2011_raw as (
    select nivel, cod,
        max(viviendas) filter (where tipo = 'Vivienda familiar') as viviendas_2011,
        max(viviendas) filter (where tipo = 'Vivienda vacía') as vacias_2011
    from {{ source('raw_parquevivienda', 'parquevivienda_censo2011') }}
    group by all
),

-- las comunidades uniprovinciales solo vienen como comunidad en la tabla de 2011
uniprov as (
    select * from (values ('03', '33'), ('04', '07'), ('06', '39'), ('13', '28'), ('14', '30'),
                          ('15', '31'), ('17', '26'), ('18', '51'), ('19', '52')) as u(cod_ccaa, cod_prov)
),

c2011 as (
    select * from c2011_raw
    union all
    select 'provincia' as nivel, u.cod_prov as cod, c.viviendas_2011, c.vacias_2011
    from c2011_raw c join uniprov u on c.nivel = 'ccaa' and c.cod = u.cod_ccaa
    where not exists (select 1 from c2011_raw x where x.nivel = 'provincia' and x.cod = u.cod_prov)
),

pob_mun as (
    select cod_mun, poblacion from {{ ref('poblacion_municipios') }} where anio = 2021 and sexo = 'Total'
),

nom_mun as (
    select cod_mun, arg_max(municipio, anio) as municipio from {{ ref('poblacion_municipios') }} group by 1
),

pob_ter as (
    select nivel, cod, poblacion from {{ ref('poblacion_territorios') }} where anio = 2021 and sexo = 'Total'
),

unido as (
    select
        c.*,
        coalesce(pm.poblacion, pt.poblacion) as poblacion,
        nm.municipio,
        tp.cod_ccaa as cod_ccaa_prov,
        v.viviendas_2011,
        v.vacias_2011
    from consumo c
    left join {{ ref('territorios_provincias') }} tp on c.nivel = 'provincia' and tp.cod_prov = c.cod
    left join nom_mun nm on c.nivel = 'municipio' and nm.cod_mun = c.cod
    left join pob_mun pm on c.nivel = 'municipio' and pm.cod_mun = c.cod
    left join pob_ter pt on c.nivel <> 'municipio' and pt.nivel = c.nivel and pt.cod = c.cod
    left join c2011 v on v.nivel = c.nivel and v.cod = c.cod
    where c.viviendas > 0
      -- «Resto de <provincia>» (código <prov>999): suma de los municipios pequeños que el INE no publica uno a uno
      and not (c.nivel = 'municipio' and c.cod like '__999')
)

select
    u.nivel,
    u.cod,
    coalesce(t.nombre, u.municipio, u.nombre_raw) as nombre,
    case when u.nivel = 'municipio' then left(u.cod, 2) when u.nivel = 'provincia' then u.cod end as cod_prov,
    case when u.nivel = 'ccaa' then u.cod when u.nivel = 'provincia' then u.cod_ccaa_prov
         when u.nivel = 'municipio' then u.cod_ccaa_raw end as cod_ccaa,
    t.ruta,
    u.viviendas,
    u.vacias,
    u.bajo_consumo,
    u.esporadicas,
    100.0 * u.vacias / u.viviendas as vacias_pct,
    100.0 * u.bajo_consumo / u.viviendas as bajo_consumo_pct,
    100.0 * u.esporadicas / u.viviendas as esporadicas_pct,
    u.mediana_consumo_kwh,
    u.poblacion,
    1000.0 * u.viviendas / u.poblacion as viviendas_por_1000_hab,
    1000.0 * u.vacias / u.poblacion as vacias_por_1000_hab,
    case
        when u.nivel <> 'municipio' then null
        when u.poblacion is null then null
        when u.poblacion < 2000 then '1. Menos de 2.000'
        when u.poblacion < 10000 then '2. De 2.000 a 10.000'
        when u.poblacion < 50000 then '3. De 10.000 a 50.000'
        when u.poblacion < 100000 then '4. De 50.000 a 100.000'
        when u.poblacion < 500000 then '5. De 100.000 a 500.000'
        else '6. Más de 500.000'
    end as tramo_poblacion,
    u.vacias_2011,
    100.0 * u.vacias_2011 / u.viviendas_2011 as vacias_2011_pct,
    u.nivel || '-' || u.cod as clave
from unido u
left join {{ ref('territorios') }} t on t.nivel = u.nivel and t.cod = u.cod
