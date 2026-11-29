-- Prestaciones por desempleo en España por año (Ministerio de Trabajo, estadística PRD,
-- cuadros PRD-E1 y PRD-E2). Una fila por año desde 2004 (gasto desde 2010).
-- El año en curso se calcula con los meses publicados (meses < 12, es_parcial = true):
-- beneficiarios y tasa de cobertura como media de los meses, gasto como suma de los meses.
--   beneficiarios                media anual de beneficiarios (último día de cada mes)
--   contributiva                 prestación contributiva (nivel contributivo, con eventuales agrarios)
--   asistencial                  subsidios (nivel asistencial: subsidio, renta agraria y
--                                subsidio de eventuales agrarios)
--   rai / pae                    renta activa de inserción / programa de activación para el
--                                empleo (2015-2021)
--   tasa_cobertura_pct           cobertura oficial del Ministerio de Trabajo (beneficiarios
--                                frente a parados registrados con experiencia laboral)
--   gasto_meur / _real           gasto total en millones de euros (incluye cotizaciones
--                                sociales); _real en euros constantes del año base
--   gasto_eur_hab_real           gasto por habitante en euros constantes
--   gasto_por_beneficiario_eur_real  gasto anual por beneficiario medio
--   cuantia_media_contributiva_eur   euros/mes de la prestación contributiva (sin cotizaciones)
with anuales as (
    select * from {{ source('raw_proteccion', 'proteccion_desempleo_evolucion') }} where mes is null
),

mensuales as (
    select * from {{ source('raw_proteccion', 'proteccion_desempleo_evolucion') }} where mes is not null
),

parcial as (
    select
        cast(anio as integer) as anio,
        count(*) as meses,
        avg(beneficiarios_total) as beneficiarios_total,
        avg(contributivo_total) as contributivo_total,
        avg(asistencial_total) as asistencial_total,
        avg(subsidio) as subsidio,
        avg(renta_agraria) as renta_agraria,
        avg(subsidio_agrarios) as subsidio_agrarios,
        avg(rai) as rai,
        avg(pae) as pae,
        avg(tasa_cobertura_pct) as tasa_cobertura_pct,
        sum(gasto_total_miles) as gasto_total_miles,
        sum(gasto_contributivo_miles) as gasto_contributivo_miles,
        sum(gasto_asistencial_miles) as gasto_asistencial_miles,
        sum(gasto_rai_miles) as gasto_rai_miles,
        avg(cuantia_media_contributiva_eur) as cuantia_media_contributiva_eur
    from mensuales
    where cast(anio as integer) not in (select cast(anio as integer) from anuales)
    group by 1
),

todo as (
    select
        cast(anio as integer) as anio, 12 as meses, beneficiarios_total, contributivo_total,
        asistencial_total, subsidio, renta_agraria, subsidio_agrarios, rai, pae, tasa_cobertura_pct,
        gasto_total_miles, gasto_contributivo_miles, gasto_asistencial_miles, gasto_rai_miles,
        cuantia_media_contributiva_eur
    from anuales
    union all
    select * from parcial
),

pob as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    t.anio,
    t.meses,
    t.meses < 12 as es_parcial,
    round(t.beneficiarios_total) as beneficiarios,
    round(t.contributivo_total) as contributiva,
    round(t.asistencial_total) as asistencial,
    round(t.subsidio) as subsidio,
    round(t.renta_agraria + t.subsidio_agrarios) as agrarios,
    round(t.rai) as rai,
    round(coalesce(t.pae, 0)) as pae,
    t.tasa_cobertura_pct,
    1000 * t.beneficiarios_total / p.poblacion as beneficiarios_por_1000_hab,
    t.gasto_total_miles / 1000 as gasto_meur,
    t.gasto_total_miles / 1000 * d.factor as gasto_meur_real,
    t.gasto_contributivo_miles / 1000 * d.factor as gasto_contributivo_meur_real,
    t.gasto_asistencial_miles / 1000 * d.factor as gasto_asistencial_meur_real,
    t.gasto_rai_miles / 1000 * d.factor as gasto_rai_meur_real,
    t.gasto_total_miles * 1000 * d.factor / p.poblacion as gasto_eur_hab_real,
    t.gasto_total_miles * 1000 * d.factor / nullif(t.beneficiarios_total, 0) as gasto_por_beneficiario_eur_real,
    t.cuantia_media_contributiva_eur,
    t.cuantia_media_contributiva_eur * d.factor as cuantia_media_contributiva_eur_real,
    d.anio_base
from todo t
left join pob p on p.anio = (select max(anio) from pob where anio <= t.anio)
left join {{ ref('deflactor') }} d on d.anio = t.anio
order by t.anio
