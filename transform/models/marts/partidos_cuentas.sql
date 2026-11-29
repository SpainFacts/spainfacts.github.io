-- Cuentas de cada formación fiscalizada por el Tribunal de Cuentas, por
-- ejercicio (2007-2020): recursos públicos ordinarios por origen, recursos
-- privados por origen, subvenciones electorales y deuda con entidades de
-- crédito al cierre, en euros corrientes y constantes, y tres indicadores de
-- elaboración propia:
--   dependencia_publica_pct = recursos públicos ordinarios /
--                              (públicos ordinarios + privados) * 100
--   anios_ingresos_deuda    = deuda con entidades de crédito /
--                              (públicos ordinarios + privados)
--   donaciones_pct          = donaciones / recursos privados * 100
-- Una fila por formación tal como la fiscaliza el Tribunal (PSOE y PSC, CiU y
-- CDC, la coalición EH Bildu y sus partidos... van por separado): sumar
-- formaciones de una misma familia puede contar dos veces el dinero que una
-- coalición transfiere a sus partidos.
with t as (
    select * from {{ ref('stg_partidos_tcu') }}
    where not es_total and partido is not null
),

nombres as (
    -- nombre más frecuente de cada clave (para enseñar)
    select clave, arg_max(formacion, n) as formacion
    from (select clave, formacion, count(*) as n from t group by clave, formacion)
    group by clave
),

piv as (
    select
        anio,
        clave,
        any_value(partido) as partido,
        any_value(familia) as familia,
        sum(valor) filter (where concepto = 'subv_estatal') as subv_estatal_eur,
        sum(valor) filter (where concepto = 'subv_autonomica') as subv_autonomica_eur,
        sum(valor) filter (where concepto = 'cortes_generales') as cortes_generales_eur,
        sum(valor) filter (where concepto = 'asambleas_autonomicas') as asambleas_autonomicas_eur,
        sum(valor) filter (where concepto = 'entidades_locales') as entidades_locales_eur,
        sum(valor) filter (where concepto = 'otras_subvenciones') as otras_subvenciones_eur,
        sum(valor) filter (where concepto = 'total_publica') as total_publica_leido,
        sum(valor) filter (where concepto = 'subv_electoral') as subv_electoral_eur,
        sum(valor) filter (where concepto = 'cuotas_afiliados') as cuotas_afiliados_eur,
        sum(valor) filter (where concepto = 'aportaciones_cargos') as aportaciones_cargos_eur,
        sum(valor) filter (where concepto = 'donaciones') as donaciones_eur,
        sum(valor) filter (where concepto in ('otros_privados', 'ingresos_electorales_privados')) as otros_privados_eur,
        sum(valor) filter (where concepto = 'total_privada') as ingresos_privados_eur,
        sum(valor) filter (where concepto = 'deuda_credito') as deuda_credito_eur,
        sum(valor) filter (where concepto = 'deuda_total') as deuda_total_eur,
        count(*) filter (where concepto in ('subv_estatal', 'subv_autonomica', 'cortes_generales',
            'asambleas_autonomicas', 'entidades_locales', 'otras_subvenciones', 'total_publica')) as n_publica
    from t
    group by anio, clave
),

calc as (
    select
        p.*,
        -- recursos públicos ordinarios: el total del cuadro o, si no lo trae (2020),
        -- la suma de sus columnas
        case when n_publica > 0 then coalesce(
            total_publica_leido,
            coalesce(subv_estatal_eur, 0) + coalesce(subv_autonomica_eur, 0) + coalesce(cortes_generales_eur, 0)
            + coalesce(asambleas_autonomicas_eur, 0) + coalesce(entidades_locales_eur, 0)
            + coalesce(otras_subvenciones_eur, 0)
        ) end as ingresos_publicos_eur
    from piv p
)

select
    c.anio,
    c.clave,
    n.formacion,
    c.partido,
    c.familia,
    bl.bloque,
    bl.color,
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
    c.otros_privados_eur,
    c.ingresos_privados_eur,
    c.deuda_credito_eur,
    c.deuda_total_eur,
    c.ingresos_publicos_eur * d.factor as ingresos_publicos_eur_real,
    c.ingresos_privados_eur * d.factor as ingresos_privados_eur_real,
    c.donaciones_eur * d.factor as donaciones_eur_real,
    c.deuda_credito_eur * d.factor as deuda_credito_eur_real,
    c.subv_electoral_eur * d.factor as subv_electoral_eur_real,
    (c.coalesce_ingresos) * d.factor as ingresos_ordinarios_eur_real,
    d.anio_base,
    100.0 * c.ingresos_publicos_eur / nullif(c.coalesce_ingresos, 0) as dependencia_publica_pct,
    c.deuda_credito_eur / nullif(c.coalesce_ingresos, 0) as anios_ingresos_deuda,
    100.0 * c.donaciones_eur / nullif(c.ingresos_privados_eur, 0) as donaciones_pct,
    -- 2016: el Tribunal incluye en «subvenciones estatales» las electorales de las
    -- generales de 2015 y 2016 (ver informe 1.378)
    (c.anio = 2016) as incluye_electorales
from (
    select *,
        case when ingresos_publicos_eur is not null and ingresos_privados_eur is not null
             then ingresos_publicos_eur + ingresos_privados_eur end as coalesce_ingresos
    from calc
) c
left join nombres n using (clave)
left join {{ ref('deflactor') }} d on d.anio = c.anio
left join {{ ref('elecciones_bloques') }} bl on bl.familia = c.familia
