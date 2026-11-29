-- Exportaciones realizadas de material de defensa de España por año (Secretaría de Estado de
-- Comercio, fila TOTAL de la tabla por países del informe anual), en euros corrientes,
-- constantes (IPC, ref deflactor; NULL antes de 1996) y por habitante (padrón del INE), y parte
-- que va a la UE y a la OTAN cuando el informe trae el detalle por país (defensa_exportaciones).
with totales as (
    select cast(anio as integer) as anio, max(valor_eur) as total_eur
    from {{ source('raw_defensa', 'defensa_exportaciones') }}
    where es_total
    group by 1
),

detalle as (
    select
        anio,
        count(case when exportaciones_meur > 0 then 1 end) as destinos,
        sum(case when es_ue then cuota_pct else 0 end) as ue_pct,
        sum(case when es_otan then cuota_pct else 0 end) as otan_pct
    from {{ ref('defensa_exportaciones') }}
    group by 1
),

pob as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    t.anio,
    t.total_eur / 1e6 as exportaciones_meur,
    t.total_eur / 1e6 * d.factor as exportaciones_meur_real,
    t.total_eur / p.poblacion * d.factor as exportaciones_eur_hab_real,
    x.destinos,
    x.ue_pct,
    x.otan_pct,
    d.anio_base
from totales t
left join detalle x on x.anio = t.anio
left join {{ ref('deflactor') }} d on d.anio = t.anio
left join pob p on p.anio = t.anio
order by t.anio
