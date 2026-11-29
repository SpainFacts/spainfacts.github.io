-- Brecha salarial de género sin ajustar (Eurostat) por país: total, por sector
-- de actividad, por edad y por jornada, y brecha de pensiones de los mayores de 65.
-- Fuentes: Eurostat earn_gr_gpgr2 (sector NACE), earn_gr_gpgr2ag (edad),
-- earn_gr_gpgr2wt (jornada) e ilc_pnp13 (brecha de pensiones, EU-SILC).
-- brecha_pct = (ganancia bruta por hora de los hombres − la de las mujeres) /
--   la de los hombres × 100. Para pensiones: (pensión media de los hombres −
--   la de las mujeres) / la de los hombres × 100, personas de 65 y más años.
-- El total oficial de Eurostat es el sector B-S_X_O (industria, construcción y
-- servicios, sin administración pública); por eso es la fila desglose = 'Total'.
with base as (
    select
        e.geo,
        e.anio,
        case
            when e.dataset = 'earn_gr_gpgr2' and e.categoria = 'B-S_X_O' then 'Total'
            when e.dataset = 'earn_gr_gpgr2' then 'Sector'
            when e.dataset = 'earn_gr_gpgr2ag' then 'Edad'
            when e.dataset = 'earn_gr_gpgr2wt' then 'Jornada'
            when e.dataset = 'ilc_pnp13' then 'Pensiones'
        end as desglose,
        case
            when e.dataset in ('earn_gr_gpgr2', 'earn_gr_gpgr2wt') then e.categoria
            when e.dataset = 'earn_gr_gpgr2ag' then e.edad
            else 'Y_GE65'
        end as cod_grupo,
        e.valor as brecha_pct
    from {{ source('raw_genero', 'genero_eurostat') }} e
    where e.dataset in ('earn_gr_gpgr2', 'earn_gr_gpgr2ag', 'earn_gr_gpgr2wt', 'ilc_pnp13')
),
etiquetas as (
    select * from (values
        ('B-S_X_O', 'Total (sin administración pública)', 0),
        ('B-S', 'Industria, construcción y servicios', 1),
        ('B-N', 'Economía de mercado', 2),
        ('B', 'Industrias extractivas', 10),
        ('C', 'Industria manufacturera', 11),
        ('D', 'Electricidad y gas', 12),
        ('E', 'Agua y residuos', 13),
        ('F', 'Construcción', 14),
        ('G', 'Comercio', 15),
        ('H', 'Transporte y almacenamiento', 16),
        ('I', 'Hostelería', 17),
        ('J', 'Información y comunicaciones', 18),
        ('K', 'Finanzas y seguros', 19),
        ('L', 'Actividades inmobiliarias', 20),
        ('M', 'Actividades profesionales y técnicas', 21),
        ('N', 'Actividades administrativas', 22),
        ('O', 'Administración pública y defensa', 23),
        ('P', 'Educación', 24),
        ('Q', 'Sanidad y servicios sociales', 25),
        ('R', 'Actividades artísticas y recreativas', 26),
        ('S', 'Otros servicios', 27),
        ('Y_LT25', 'Menos de 25 años', 30),
        ('Y25-34', 'De 25 a 34 años', 31),
        ('Y35-44', 'De 35 a 44 años', 32),
        ('Y45-54', 'De 45 a 54 años', 33),
        ('Y55-64', 'De 55 a 64 años', 34),
        ('Y_GE65', '65 y más años', 35),
        ('FT', 'Jornada completa', 40),
        ('PT', 'Jornada parcial', 41)
    ) as t(cod_grupo, grupo, orden)
)
select
    coalesce(p.cod_pais, b.geo) as cod_pais,
    coalesce(p.pais, b.geo) as pais,
    coalesce(p.es_ue, false) as es_ue,
    cast(b.anio as integer) as anio,
    b.desglose,
    b.cod_grupo,
    case when b.desglose = 'Pensiones' then 'Pensión, 65 y más años' else t.grupo end as grupo,
    t.orden,
    b.brecha_pct
from base b
left join etiquetas t on t.cod_grupo = b.cod_grupo
left join {{ ref('paises_iso') }} p on p.eurostat = b.geo
where b.desglose is not null
