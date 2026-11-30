-- El Gobierno de Sánchez en cifras: serie anual ajustada (por habitante, en tasa o en euros
-- constantes) de todos los indicadores del balance: los 50 de España en cifras y los añadidos en
-- sanchez_catalogo. Mismas reglas que cifras_indicadores (solo años completos, población
-- residente a 1 de enero, deflactor del IPC), así que para los 50 comunes da los mismos valores.
-- Marca los años del mandato (seed sanchez_mandato). Elaboración propia; método en
-- docs/elaboracion-propia/gobierno-sanchez.md.
with catalogo as (
    select * from {{ ref('stg_sanchez_catalogo') }}
),

mandato as (
    select * from {{ ref('sanchez_mandato') }}
),

ultimo_anio_completo as (
    select max(anio) as anio from {{ ref('deflactor') }} where meses = 12
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),

valores as (
    select indicador_id, anio, valor_bruto from {{ ref('stg_cifras_valores') }}
    union all
    select indicador_id, anio, valor_bruto from {{ ref('stg_sanchez_valores') }}
),

ajustado as (
    select
        v.indicador_id,
        v.anio,
        v.valor_bruto
            * case when c.deflactar then d.factor else 1 end
            / case when c.por_habitantes is not null then p.poblacion / c.por_habitantes else 1 end
            as valor,
        case when c.deflactar or c.unidad like 'euros constantes%' then d.anio_base end as anio_base
    from valores v
    join catalogo c using (indicador_id)
    left join {{ ref('deflactor') }} d on d.anio = v.anio
    left join poblacion p on p.anio = v.anio
    where v.anio <= (select anio from ultimo_anio_completo)
      and v.valor_bruto is not null
)

select
    a.indicador_id,
    c.orden,
    c.orden_tema,
    a.anio,
    a.valor,
    a.anio_base,
    -- años tocados por el mandato: desde el de la toma de posesión hasta el de su final
    a.anio between year(m.fecha_inicio) and year(m.fecha_fin) as en_mandato
from ajustado a
join catalogo c using (indicador_id)
cross join mandato m
where a.valor is not null and isfinite(a.valor)
order by c.orden, a.anio
