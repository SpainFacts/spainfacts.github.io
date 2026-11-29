-- Totales de todas las formaciones fiscalizadas por el Tribunal de Cuentas en
-- cada ejercicio (filas TOTAL de los cuadros resumen; 2007-2020), en euros
-- corrientes, constantes y por habitante. Las formaciones fiscalizadas cambian
-- de un año a otro (las que reciben subvención estatal o autonómica; en 2020,
-- 25): los totales cubren a todas ellas, no a todos los partidos inscritos.
with t as (
    select anio, concepto, sum(valor) as valor
    from {{ ref('stg_partidos_tcu') }}
    where es_total
    group by anio, concepto
),

formaciones as (
    select anio, count(distinct clave) as formaciones
    from {{ ref('stg_partidos_tcu') }}
    where not es_total and concepto in ('subv_estatal', 'total_publica')
    group by anio
),

p as (
    select
        anio,
        max(valor) filter (where concepto = 'subv_estatal') as subv_estatal_eur,
        max(valor) filter (where concepto = 'subv_autonomica') as subv_autonomica_eur,
        max(valor) filter (where concepto = 'cortes_generales') as cortes_generales_eur,
        max(valor) filter (where concepto = 'asambleas_autonomicas') as asambleas_autonomicas_eur,
        max(valor) filter (where concepto = 'entidades_locales') as entidades_locales_eur,
        max(valor) filter (where concepto = 'otras_subvenciones') as otras_subvenciones_eur,
        max(valor) filter (where concepto = 'total_publica') as total_publica_leido,
        max(valor) filter (where concepto = 'subv_electoral') as subv_electoral_eur,
        max(valor) filter (where concepto = 'cuotas_afiliados') as cuotas_afiliados_eur,
        max(valor) filter (where concepto = 'aportaciones_cargos') as aportaciones_cargos_eur,
        max(valor) filter (where concepto = 'donaciones') as donaciones_eur,
        max(valor) filter (where concepto = 'total_privada') as ingresos_privados_eur,
        max(valor) filter (where concepto = 'deuda_credito') as deuda_credito_eur
    from t
    group by anio
),

calc as (
    select *,
        coalesce(total_publica_leido,
            coalesce(subv_estatal_eur, 0) + coalesce(subv_autonomica_eur, 0) + coalesce(cortes_generales_eur, 0)
            + coalesce(asambleas_autonomicas_eur, 0) + coalesce(entidades_locales_eur, 0)
            + coalesce(otras_subvenciones_eur, 0)) as ingresos_publicos_eur
    from p
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    c.anio,
    f.formaciones,
    c.subv_estatal_eur,
    c.subv_autonomica_eur,
    c.cortes_generales_eur,
    c.asambleas_autonomicas_eur,
    c.entidades_locales_eur,
    c.otras_subvenciones_eur,
    c.ingresos_publicos_eur,
    c.subv_electoral_eur,
    c.cuotas_afiliados_eur,
    c.aportaciones_cargos_eur,
    c.donaciones_eur,
    c.ingresos_privados_eur,
    c.deuda_credito_eur,
    c.ingresos_publicos_eur * d.factor as ingresos_publicos_eur_real,
    c.ingresos_privados_eur * d.factor as ingresos_privados_eur_real,
    c.subv_electoral_eur * d.factor as subv_electoral_eur_real,
    c.donaciones_eur * d.factor as donaciones_eur_real,
    c.deuda_credito_eur * d.factor as deuda_credito_eur_real,
    c.ingresos_publicos_eur * d.factor / po.poblacion as ingresos_publicos_eur_hab_real,
    c.ingresos_privados_eur * d.factor / po.poblacion as ingresos_privados_eur_hab_real,
    c.subv_electoral_eur * d.factor / po.poblacion as subv_electoral_eur_hab_real,
    c.deuda_credito_eur * d.factor / po.poblacion as deuda_credito_eur_hab_real,
    d.anio_base,
    po.poblacion,
    100.0 * c.ingresos_publicos_eur / nullif(c.ingresos_publicos_eur + c.ingresos_privados_eur, 0) as dependencia_publica_pct,
    c.deuda_credito_eur / nullif(c.ingresos_publicos_eur + c.ingresos_privados_eur, 0) as anios_ingresos_deuda,
    (c.anio = 2016) as incluye_electorales
from calc c
left join formaciones f using (anio)
left join {{ ref('deflactor') }} d on d.anio = c.anio
left join poblacion po on po.anio = c.anio
