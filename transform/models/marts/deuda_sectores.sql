-- Deuda pública de España por subsector de las administraciones, anual desde 1995
-- (Eurostat gov_10dd_edpt1, notificación del Procedimiento de Déficit Excesivo).
--   deuda_*: deuda bruta consolidada a 31 de diciembre (GD).
--   (Eurostat no publica los intereses por subsector en esta tabla: van en deuda_paises.)
--   saldo_pib_pct: capacidad (+) o necesidad (-) de financiación (B9), % del PIB.
-- Por habitante: población de España (poblacion_territorios, padrón INE).
-- Euros reales: deflactor (IPC del INE), euros del año base (anio_base).
-- Ojo: la deuda de cada subsector no está consolidada entre subsectores (los
-- préstamos del Estado a las comunidades por el FLA cuentan en las dos); por eso
-- la suma de subsectores supera al total de las AAPP.
with pde as (
    select
        cast(anio as integer) as anio,
        sector as cod_sector,
        max(case when na_item = 'GD' and unidad = 'MIO_EUR' then valor end) as deuda_meur,
        max(case when na_item = 'GD' and unidad = 'PC_GDP' then valor end) as deuda_pib_pct,
        max(case when na_item = 'B9' and unidad = 'PC_GDP' then valor end) as saldo_pib_pct
    from {{ source('raw_deuda', 'deuda_eurostat_pde') }}
    where geo = 'ES' and sector in ('S13', 'S1311', 'S1312', 'S1313', 'S1314')
    group by 1, 2
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    p.anio,
    p.cod_sector,
    case p.cod_sector
        when 'S13' then 'Total AAPP'
        when 'S1311' then 'Administración central'
        when 'S1312' then 'Comunidades autónomas'
        when 'S1313' then 'Corporaciones locales'
        when 'S1314' then 'Seguridad Social'
    end as sector,
    case p.cod_sector when 'S13' then 0 when 'S1311' then 1 when 'S1312' then 2 when 'S1313' then 3 else 4 end as orden,
    p.deuda_meur,
    p.deuda_pib_pct,
    p.deuda_meur * 1e6 / pob.poblacion as deuda_eur_hab,
    p.deuda_meur * 1e6 / pob.poblacion * d.factor as deuda_eur_hab_real,
    p.saldo_pib_pct,
    d.anio_base
from pde p
left join poblacion pob on pob.anio = p.anio
left join {{ ref('deflactor') }} d on d.anio = p.anio
where p.deuda_meur is not null
order by p.anio, orden
