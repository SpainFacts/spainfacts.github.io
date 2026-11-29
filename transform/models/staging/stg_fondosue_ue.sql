-- Presupuesto de la UE por país y año (Comisión Europea): gasto por política e ingresos en una fila.
-- Millones de euros corrientes. Código de país ya en ISO 3166-1 alfa-2 (EL -> GR, UK -> GB).
with gasto as (
    select anio, cod_pais_fuente, concepto, sum(valor_meur) as v
    from {{ source('raw_fondosue', 'fondosue_ue_gasto') }}
    group by 1, 2, 3
),
g as (
    select
        anio, cod_pais_fuente,
        sum(v) filter (where concepto = 'gasto_total') as gasto_total,
        sum(v) filter (where concepto = 'agricultura') as agricultura,
        sum(v) filter (where concepto = 'desarrollo_rural') as desarrollo_rural,
        sum(v) filter (where concepto = 'agricultura_mercados') as agricultura_mercados,
        sum(v) filter (where concepto = 'recursos_naturales') as recursos_naturales,
        sum(v) filter (where concepto = 'rural_medioambiente') as rural_medioambiente,
        sum(v) filter (where concepto = 'cohesion') as cohesion,
        sum(v) filter (where concepto = 'competitividad') as competitividad,
        sum(v) filter (where concepto = 'administracion') as administracion,
        sum(v) filter (where concepto = 'ngeu_total') as ngeu_total,
        sum(v) filter (where concepto = 'ngeu_mrr') as ngeu_mrr
    from gasto
    group by 1, 2
),
ingresos as (
    select anio, cod_pais_fuente, concepto, sum(valor_meur) as v
    from {{ source('raw_fondosue', 'fondosue_ue_ingresos') }}
    group by 1, 2, 3
),
i as (
    select
        anio, cod_pais_fuente,
        sum(v) filter (where concepto = 'contribucion_nacional') as contribucion_nacional,
        sum(v) filter (where concepto = 'recurso_iva') as recurso_iva,
        sum(v) filter (where concepto = 'recurso_rnb') as recurso_rnb,
        sum(v) filter (where concepto = 'reduccion_bruta') as reduccion_bruta,
        sum(v) filter (where concepto = 'recurso_plastico') as recurso_plastico,
        sum(v) filter (where concepto = 'saldos_ajustes') as saldos_ajustes,
        sum(v) filter (where concepto = 'rpt') as rpt,
        sum(v) filter (where concepto in ('aranceles', 'cotizaciones_azucar')) as aranceles,
        sum(v) filter (where concepto = 'rnb') as rnb
    from ingresos
    group by 1, 2
)
select
    g.anio,
    case g.cod_pais_fuente when 'EL' then 'GR' when 'UK' then 'GB' else g.cod_pais_fuente end as cod_pais,
    -- gasto asignado: desde 2021 la tabla principal no incluye NextGenerationEU, que se suma aparte
    coalesce(g.gasto_total, 0) + coalesce(g.ngeu_total, 0) as gasto_ue_meur,
    coalesce(g.ngeu_total, 0) as gasto_ngeu_meur,
    coalesce(g.ngeu_mrr, 0) as gasto_ngeu_mrr_meur,
    coalesce(g.ngeu_total, 0) - coalesce(g.ngeu_mrr, 0) as gasto_ngeu_otros_meur,
    coalesce(g.administracion, 0) as gasto_administracion_meur,
    coalesce(case when g.anio <= 2006 then g.agricultura - coalesce(g.desarrollo_rural, 0)
                  else g.agricultura_mercados end, 0) as pac_mercados_meur,
    coalesce(case when g.anio <= 2006 then g.desarrollo_rural
                  when g.anio <= 2020 then g.recursos_naturales - g.agricultura_mercados
                  else g.rural_medioambiente end, 0) as rural_medioambiente_meur,
    coalesce(g.cohesion, 0) as cohesion_meur,
    coalesce(g.competitividad, 0) as competitividad_meur,
    coalesce(g.gasto_total, 0) as gasto_sin_ngeu_meur,
    -- contribución nacional: IVA + RNB + correcciones; desde 2021 también plástico y saldos y ajustes
    case when g.anio <= 2020 then i.contribucion_nacional
         else coalesce(i.recurso_iva, 0) + coalesce(i.recurso_rnb, 0) + coalesce(i.reduccion_bruta, 0)
              + coalesce(i.recurso_plastico, 0) + coalesce(i.saldos_ajustes, 0) end as aportacion_nacional_meur,
    case when g.anio <= 2020 then i.rpt else i.aranceles end as rpt_meur,
    i.rnb as rnb_meur
from g
left join i using (anio, cod_pais_fuente)
-- países que no eran miembros ese año: sin RNB ni contribución
where i.rnb is not null and i.rnb > 0
