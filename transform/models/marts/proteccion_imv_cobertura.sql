-- Elaboración propia: cobertura del Ingreso Mínimo Vital frente a la población con renta
-- baja, por España, comunidad y provincia. Una fila por año y territorio, para los años en
-- que hay a la vez Atlas de Distribución de Renta (INE ADRH) y nómina del IMV.
--   bajo_40_pct / bajo_60_pct    % de la población con ingresos por unidad de consumo por
--                                debajo del 40 % / 60 % de la mediana nacional (ADRH 53694)
--   personas_bajo_40 / _60       esos porcentajes por la población del padrón del año
--   beneficiarios_imv            beneficiarios del IMV, media de los meses publicados del año
--   meses_imv                    meses de nómina con los que se calcula la media
--   cobertura_40_pct             beneficiarios del IMV por cada 100 personas bajo el 40 %
--   cobertura_60_pct             beneficiarios del IMV por cada 100 personas bajo el 60 %
-- No es una tasa de cobertura en sentido estricto (no son las mismas personas ni la misma
-- definición de renta): ver docs/elaboracion-propia/proteccion.md
with nombres_ccaa as (
    select nombre_ine, cod_ccaa as cod from {{ ref('ine_ccaa_nombres') }}
),

-- variantes de nombre de la tabla 53694 que no están en el seed ine_provincias_nombres
nombres_extra (nombre_ine, cod) as (
    values ('Araba/Álava', '01'), ('Balears, Illes', '07'), ('Coruña, A', '15'), ('Gipuzkoa', '20'),
           ('Rioja, La', '26'), ('Palmas, Las', '35'), ('Bizkaia', '48')
),

nombres_prov as (
    select nombre_ine, cod_prov as cod from {{ ref('ine_provincias_nombres') }}
    union all
    select nombre_ine, cod from nombres_extra
    where nombre_ine not in (select nombre_ine from {{ ref('ine_provincias_nombres') }})
),

adrh as (
    select
        a.nivel,
        case a.nivel when 'pais' then '00'
            when 'ccaa' then c.cod
            else p.cod end as cod,
        cast(a.anio as integer) as anio,
        max(case when a.umbral_pct_mediana = 40 then a.pct end) as bajo_40_pct,
        max(case when a.umbral_pct_mediana = 60 then a.pct end) as bajo_60_pct
    from {{ source('raw_proteccion', 'proteccion_adrh_umbrales') }} a
    left join nombres_ccaa c on a.nivel = 'ccaa' and c.nombre_ine = a.nombre
    left join nombres_prov p on a.nivel = 'provincia' and p.nombre_ine = a.nombre
    group by 1, 2, 3
),

imv as (
    select nivel, cod, anio, avg(beneficiarios) as beneficiarios_imv, avg(hogares) as hogares_imv,
        count(*) as meses_imv
    from {{ ref('proteccion_imv_mensual') }}
    group by 1, 2, 3
),

pob as (
    select nivel, cod, anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
)

select
    a.anio,
    a.nivel,
    a.cod,
    t.nombre,
    p.poblacion,
    a.bajo_40_pct,
    a.bajo_60_pct,
    round(a.bajo_40_pct / 100 * p.poblacion) as personas_bajo_40,
    round(a.bajo_60_pct / 100 * p.poblacion) as personas_bajo_60,
    round(i.beneficiarios_imv) as beneficiarios_imv,
    round(i.hogares_imv) as hogares_imv,
    i.meses_imv,
    1000 * i.beneficiarios_imv / p.poblacion as beneficiarios_imv_por_1000_hab,
    100 * i.beneficiarios_imv / nullif(a.bajo_40_pct / 100 * p.poblacion, 0) as cobertura_40_pct,
    100 * i.beneficiarios_imv / nullif(a.bajo_60_pct / 100 * p.poblacion, 0) as cobertura_60_pct
from adrh a
join imv i on i.nivel = a.nivel and i.cod = a.cod and i.anio = a.anio
join pob p on p.nivel = a.nivel and p.cod = a.cod and p.anio = a.anio
left join {{ ref('territorios') }} t on t.nivel = a.nivel and t.cod = a.cod
where a.cod is not null and a.bajo_40_pct is not null
order by a.anio, a.nivel, a.cod
