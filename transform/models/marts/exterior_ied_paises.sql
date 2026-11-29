-- Inversión directa bruta por país y año (DataInvex, operaciones no ETVE):
--   sentido = 'recibida': inversión extranjera en España por país del inversor último
--     (el dueño final, no la sociedad intermedia por la que pasa el dinero);
--   sentido = 'emitida': inversión española en el exterior por país inmediato de destino.
-- Millones de euros corrientes y constantes (deflactor IPC) y cuota en el total del año.
-- Los nombres de DataInvex se traducen a ISO2 comparándolos sin tildes con paises_iso y,
-- si no coinciden, con el seed exterior_datainvex_paises. Lo que no casa (territorios,
-- organismos, «España» como inversor último de capital que vuelve) se agrupa en 'ZZ'.
with base as (
    select
        r.anio, r.sentido,
        coalesce(a.cod_pais, p.cod_pais, 'ZZ') as cod_pais,
        sum(r.valor_miles_eur) / 1000 as bruta_meur
    from {{ source('raw_exterior', 'exterior_datainvex') }} r
    left join {{ ref('exterior_datainvex_paises') }} a
        on strip_accents(upper(a.nombre_datainvex)) = strip_accents(upper(trim(r.elemento)))
    left join {{ ref('paises_iso') }} p
        on strip_accents(upper(p.pais)) = strip_accents(upper(trim(r.elemento))) and not p.es_agregado
    where r.dimension = 'pais' and r.medida = 'bruta' and r.anio is not null
    group by 1, 2, 3
)

select
    b.anio,
    b.sentido,
    b.cod_pais,
    coalesce(p.pais, x.pais, 'Otros y no especificados') as pais,
    coalesce(p.es_ue, false) as es_ue,
    b.bruta_meur,
    b.bruta_meur * d.factor as bruta_meur_real,
    100 * b.bruta_meur / sum(b.bruta_meur) over (partition by b.anio, b.sentido) as cuota_pct,
    d.anio_base
from base b
left join {{ ref('paises_iso') }} p on p.cod_pais = b.cod_pais
left join (select distinct cod_pais, pais from {{ ref('exterior_paises_extra') }}) x on x.cod_pais = b.cod_pais
left join {{ ref('deflactor') }} d on d.anio = b.anio
where b.bruta_meur <> 0
order by b.sentido, b.anio, b.bruta_meur desc
