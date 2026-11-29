-- Elaboración propia: fallecidos por 1.000 millones de vehículos-km en turismos y en motos y
-- ciclomotores en España desde 2016 (fallecidos de la DGT entre vehículos-km de Eurostat), y el
-- riesgo relativo de ir en moto frente a ir en turismo. Antes de 2016 los vehículos-km de las
-- motos se calculaban de otra forma (salto de 1.535 a 3.864 millones) y no se usan.
with fallecidos as (
    select
        anio,
        case when usuario in ('motocicleta', 'ciclomotor') then 'moto' else usuario end as vehiculo,
        sum(fallecidos) as fallecidos,
        sum(heridos_hospitalizados) as heridos_hospitalizados
    from {{ ref('vial_usuarios') }}
    where zona = 'todas' and usuario in ('turismo', 'motocicleta', 'ciclomotor')
    group by 1, 2
),

vehkm as (
    select
        cast(anio as integer) as anio,
        case vehiculo when 'CAR' then 'turismo' when 'MOTO_MOP' then 'moto' end as vehiculo,
        mio_vehkm
    from {{ source('raw_vial', 'vial_eurostat_vehkm') }}
    where geo = 'ES' and vehiculo in ('CAR', 'MOTO_MOP')
),

tasas as (
    select
        f.anio,
        f.vehiculo,
        case f.vehiculo when 'turismo' then 'Turismos' else 'Motos y ciclomotores' end as vehiculo_nombre,
        f.fallecidos,
        f.heridos_hospitalizados,
        v.mio_vehkm,
        1000.0 * f.fallecidos / v.mio_vehkm as fallecidos_por_1000m_vehkm,
        1000.0 * f.heridos_hospitalizados / v.mio_vehkm as heridos_hospitalizados_por_1000m_vehkm
    from fallecidos f
    join vehkm v on v.anio = f.anio and v.vehiculo = f.vehiculo
    where f.anio >= 2016
)

select
    t.*,
    t.fallecidos_por_1000m_vehkm / c.fallecidos_por_1000m_vehkm as riesgo_relativo_turismo
from tasas t
join tasas c on c.anio = t.anio and c.vehiculo = 'turismo'
order by t.anio, t.vehiculo
