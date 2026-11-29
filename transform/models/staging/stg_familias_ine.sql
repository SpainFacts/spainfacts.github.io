-- Series del INE (Tempus) del tema familias con el territorio traducido a código INE.
-- El nombre de cada serie trae las dimensiones separadas por «. »; se parte en piezas
-- (p1..p7) y se busca la pieza que es un territorio (comunidad o provincia).
-- TRAMPA: las tablas de provincia de la ENSD/IDB usan nombres distintos de los de
-- ine_provincias_nombres («Coruña, A», «Araba/Álava», «Bizkaia»...): se añaden alias aquí.
with alias_prov as (
    select * from (values
        ('Coruña, A', '15'), ('Gipuzkoa', '20'), ('Araba/Álava', '01'), ('Balears, Illes', '07'),
        ('Bizkaia', '48'), ('Rioja, La', '26'), ('Palmas, Las', '35')
    ) as t(nombre_ine, cod_prov)
),

nombres as (
    select nombre_ine, 'ccaa' as nivel, cod_ccaa as cod from {{ ref('ine_ccaa_nombres') }}
    where nombre_ine <> 'Total Nacional'
    union all
    select nombre_ine, 'provincia', cod_prov from {{ ref('ine_provincias_nombres') }}
    union all
    select nombre_ine, 'provincia', cod_prov from alias_prov
),

piezas as (
    select
        tabla,
        cast(anyo as integer) as anio,
        cast(valor as double) as valor,
        serie,
        -- tablas provinciales: el nombre de la región se interpreta como provincia
        case when tabla in ('1493', '25212') then 'provincia' else 'ccaa' end as nivel_tabla,
        list_filter(
            list_transform(regexp_split_to_array(serie, '\.\s+|\.$'), x -> trim(x)),
            x -> x <> ''
        ) as p
    from {{ source('raw_familias', 'familias_ine') }}
    where serie not like '%,%,%,%'   -- series con formato de comas (1444 por nacionalidad)
),

con_territorio as (
    select
        pz.*,
        case
            when list_contains(pz.p, 'Total Nacional') then 'pais'
            else n.nivel
        end as nivel,
        case
            when list_contains(pz.p, 'Total Nacional') then '00'
            else n.cod
        end as cod
    from piezas pz
    left join nombres n
        on list_contains(pz.p, n.nombre_ine)
       and n.nivel = pz.nivel_tabla
)

select
    tabla,
    anio,
    nivel,
    cod,
    valor,
    serie,
    p[1] as p1, p[2] as p2, p[3] as p3, p[4] as p4, p[5] as p5, p[6] as p6, p[7] as p7
from con_territorio
where cod is not null
  -- las tablas provinciales repiten el Total Nacional de las de comunidad: se descarta
  and not (tabla in ('1493', '25212') and nivel = 'pais')
