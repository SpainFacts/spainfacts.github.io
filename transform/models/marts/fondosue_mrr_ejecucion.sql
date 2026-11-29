-- Ejecución presupuestaria del Mecanismo de Recuperación y Resiliencia en el presupuesto del Estado
-- (servicio 50), por año (IGAE, estadística mensual de ejecución, libro de diciembre; el año en curso
-- con el último mes publicado). Elaboración propia: lo presupuestado frente a lo gastado y pagado
-- (crédito definitivo, obligaciones reconocidas netas y pagos), en euros constantes y por habitante.
-- Miles de euros en origen -> millones.
with s as (
    select
        anio, max(mes) as mes,
        sum(credito_inicial) / 1e3 as credito_inicial_meur,
        sum(coalesce(modificaciones, 0) - coalesce(adaptacion_prorroga, 0)) / 1e3 as modificaciones_meur,
        sum(credito_definitivo) / 1e3 as credito_definitivo_meur,
        sum(comprometido) / 1e3 as comprometido_meur,
        sum(obligaciones) / 1e3 as obligaciones_meur,
        sum(pagos) / 1e3 as pagos_meur
    from {{ source('raw_fondosue', 'fondosue_mrr_secciones') }}
    group by 1
),
pob as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),
pob_ult as (select max(anio) as anio_max from pob)
select
    s.anio,
    s.mes,
    s.mes < 12 as es_parcial,
    s.credito_inicial_meur,
    s.modificaciones_meur,
    s.credito_definitivo_meur,
    s.comprometido_meur,
    s.obligaciones_meur,
    s.pagos_meur,
    s.credito_definitivo_meur - s.obligaciones_meur as credito_sin_ejecutar_meur,
    s.obligaciones_meur - s.pagos_meur as obligaciones_pendientes_pago_meur,
    100 * s.obligaciones_meur / nullif(s.credito_definitivo_meur, 0) as ejecucion_pct,
    100 * s.pagos_meur / nullif(s.obligaciones_meur, 0) as pagado_sobre_obligaciones_pct,
    s.credito_definitivo_meur * d.factor as credito_definitivo_meur_real,
    s.obligaciones_meur * d.factor as obligaciones_meur_real,
    s.pagos_meur * d.factor as pagos_meur_real,
    1e6 * s.credito_definitivo_meur * d.factor / p.poblacion as credito_definitivo_eur_hab_real,
    1e6 * s.obligaciones_meur * d.factor / p.poblacion as obligaciones_eur_hab_real,
    1e6 * s.pagos_meur * d.factor / p.poblacion as pagos_eur_hab_real,
    sum(s.obligaciones_meur * d.factor) over (order by s.anio) as obligaciones_acum_meur_real,
    sum(s.pagos_meur * d.factor) over (order by s.anio) as pagos_acum_meur_real,
    d.anio_base
from s
cross join pob_ult
left join pob p on p.anio = least(s.anio, pob_ult.anio_max)
left join {{ ref('deflactor') }} d on d.anio = s.anio
