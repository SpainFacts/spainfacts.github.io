-- Saldo de cada Estado miembro con el presupuesto de la UE, 2000-último año (Comisión Europea, EU
-- spending and revenue). Elaboración propia del saldo operativo con el método de la Comisión:
--   gasto operativo = gasto asignado sin administración ni NextGenerationEU
--   saldo operativo = gasto operativo - contribución nacional * (gasto operativo UE / contribución nacional UE)
-- Los recursos propios tradicionales (aranceles) no cuentan como aportación del país. NextGenerationEU se
-- financia con deuda de la UE: saldo estimado = lo recibido - cuota de RNB del país * total repartido.
with base as (
    select * from {{ ref('stg_fondosue_ue') }}
    where aportacion_nacional_meur > 0  -- solo países miembros ese año
),
totales as (
    select
        anio,
        sum(gasto_sin_ngeu_meur - gasto_administracion_meur) as oe_ue,
        sum(aportacion_nacional_meur) as nc_ue,
        sum(gasto_ngeu_meur) as ngeu_ue,
        sum(rnb_meur) as rnb_ue
    from base
    group by 1
),
calc as (
    select
        b.*,
        b.gasto_sin_ngeu_meur - b.gasto_administracion_meur as gasto_operativo_meur,
        b.gasto_sin_ngeu_meur - b.gasto_administracion_meur
            - b.aportacion_nacional_meur * t.oe_ue / nullif(t.nc_ue, 0) as saldo_operativo_meur,
        b.gasto_ngeu_meur - b.rnb_meur / nullif(t.rnb_ue, 0) * t.ngeu_ue as saldo_ngeu_estimado_meur,
        b.gasto_ue_meur - b.aportacion_nacional_meur - coalesce(b.rpt_meur, 0) as saldo_contable_meur
    from base b
    join totales t using (anio)
),
pob_ult as (
    select cod_pais, max(anio) as anio_max from {{ ref('poblacion_paises') }} group by 1
),
pob as (
    -- población del año; para un año sin dato, la del último disponible
    select c.anio, c.cod_pais, p.poblacion
    from calc c
    join pob_ult u on u.cod_pais = c.cod_pais
    join {{ ref('poblacion_paises') }} p on p.cod_pais = c.cod_pais and p.anio = least(c.anio, u.anio_max)
),
final as (
    select
        c.anio,
        c.cod_pais,
        pi.pais,
        c.cod_pais <> 'GB' as es_ue_actual,
        pob.poblacion,
        c.gasto_ue_meur,
        c.gasto_ngeu_meur,
        c.gasto_operativo_meur,
        c.aportacion_nacional_meur,
        c.rpt_meur,
        c.aportacion_nacional_meur + coalesce(c.rpt_meur, 0) as recursos_propios_meur,
        c.saldo_operativo_meur,
        c.saldo_ngeu_estimado_meur,
        c.saldo_contable_meur,
        c.rnb_meur,
        100 * c.gasto_ue_meur / nullif(c.rnb_meur, 0) as gasto_ue_pct_rnb,
        100 * c.aportacion_nacional_meur / nullif(c.rnb_meur, 0) as aportacion_nacional_pct_rnb,
        100 * c.saldo_operativo_meur / nullif(c.rnb_meur, 0) as saldo_operativo_pct_rnb,
        100 * c.saldo_ngeu_estimado_meur / nullif(c.rnb_meur, 0) as saldo_ngeu_estimado_pct_rnb,
        d.anio_base,
        c.gasto_ue_meur * d.factor as gasto_ue_meur_real,
        c.saldo_operativo_meur * d.factor as saldo_operativo_meur_real,
        1e6 * c.gasto_ue_meur * d.factor / pob.poblacion as gasto_ue_eur_hab_real,
        1e6 * c.gasto_ngeu_meur * d.factor / pob.poblacion as gasto_ngeu_eur_hab_real,
        1e6 * (c.aportacion_nacional_meur + coalesce(c.rpt_meur, 0)) * d.factor / pob.poblacion as recursos_propios_eur_hab_real,
        1e6 * c.aportacion_nacional_meur * d.factor / pob.poblacion as aportacion_nacional_eur_hab_real,
        1e6 * c.saldo_operativo_meur * d.factor / pob.poblacion as saldo_operativo_eur_hab_real,
        1e6 * c.saldo_ngeu_estimado_meur * d.factor / pob.poblacion as saldo_ngeu_estimado_eur_hab_real
    from calc c
    left join {{ ref('paises_iso') }} pi on pi.cod_pais = c.cod_pais
    left join pob on pob.cod_pais = c.cod_pais and pob.anio = c.anio
    left join {{ ref('deflactor_paises') }} d on d.cod_pais = c.cod_pais and d.anio = c.anio
)
select
    *,
    sum(saldo_operativo_meur_real) over (partition by cod_pais order by anio) as saldo_operativo_acum_meur_real,
    sum(saldo_operativo_eur_hab_real) over (partition by cod_pais order by anio) as saldo_operativo_acum_eur_hab_real
from final
