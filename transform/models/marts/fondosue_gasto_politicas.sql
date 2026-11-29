-- Gasto del presupuesto de la UE en cada Estado miembro por política, 2000-último año (Comisión Europea).
-- Las rúbricas cambian con cada marco financiero; se agrupan en 8 políticas comparables y «otras» es la
-- diferencia con el total, así que la suma de las políticas es el gasto asignado del país.
with base as (
    select * from {{ ref('stg_fondosue_ue') }}
    where aportacion_nacional_meur > 0
),
largo as (
    select anio, cod_pais, 'pac_mercados' as politica_cod, pac_mercados_meur as gasto_meur from base
    union all select anio, cod_pais, 'rural_medioambiente', rural_medioambiente_meur from base
    union all select anio, cod_pais, 'cohesion', cohesion_meur from base
    union all select anio, cod_pais, 'competitividad', competitividad_meur from base
    union all select anio, cod_pais, 'administracion', gasto_administracion_meur from base
    union all select anio, cod_pais, 'otras',
        gasto_sin_ngeu_meur - pac_mercados_meur - rural_medioambiente_meur - cohesion_meur
        - competitividad_meur - gasto_administracion_meur from base
    union all select anio, cod_pais, 'ngeu_mrr', gasto_ngeu_mrr_meur from base where anio >= 2021
    union all select anio, cod_pais, 'ngeu_otros', gasto_ngeu_otros_meur from base where anio >= 2021
),
pob_ult as (
    select cod_pais, max(anio) as anio_max from {{ ref('poblacion_paises') }} group by 1
)
select
    l.anio,
    l.cod_pais,
    pi.pais,
    l.politica_cod,
    case l.politica_cod
        when 'pac_mercados' then 'PAC: pagos directos y mercados'
        when 'rural_medioambiente' then 'Desarrollo rural, pesca y medio ambiente'
        when 'cohesion' then 'Cohesión (fondos regionales y sociales)'
        when 'competitividad' then 'Investigación, competitividad y redes'
        when 'administracion' then 'Administración de la UE'
        when 'otras' then 'Otras (ciudadanía, seguridad, compensaciones...)'
        when 'ngeu_mrr' then 'NextGenerationEU: Mecanismo de Recuperación'
        when 'ngeu_otros' then 'NextGenerationEU: otros (REACT-EU, Transición Justa...)'
    end as politica,
    l.gasto_meur,
    l.gasto_meur * d.factor as gasto_meur_real,
    1e6 * l.gasto_meur * d.factor / p.poblacion as gasto_eur_hab_real,
    100 * l.gasto_meur / nullif(b.rnb_meur, 0) as gasto_pct_rnb,
    d.anio_base
from largo l
join base b on b.anio = l.anio and b.cod_pais = l.cod_pais
left join {{ ref('paises_iso') }} pi on pi.cod_pais = l.cod_pais
left join pob_ult u on u.cod_pais = l.cod_pais
left join {{ ref('poblacion_paises') }} p on p.cod_pais = l.cod_pais and p.anio = least(l.anio, u.anio_max)
left join {{ ref('deflactor_paises') }} d on d.cod_pais = l.cod_pais and d.anio = l.anio
