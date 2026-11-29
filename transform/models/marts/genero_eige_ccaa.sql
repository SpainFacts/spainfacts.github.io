-- Mujeres en los parlamentos y gobiernos autonómicos, por comunidad y año (EIGE,
-- Gender Statistics Database, wmid_region). Datos de la última ola de cada año.
-- cod_ccaa '00' es el conjunto de las comunidades (ES_ALL), no el Gobierno de España.
-- presidencia = 100 si la preside una mujer y 0 si un hombre.
with region as (
    select * from (values
        ('ES_ALL', '00'), ('ES_ANDA', '01'), ('ES_ARAG', '02'), ('ES_ASTU', '03'),
        ('ES_ILLE', '04'), ('ES_CANA', '05'), ('ES_CANT', '06'), ('ES_CAST_LEO', '07'),
        ('ES_CAST_MAN', '08'), ('ES_CATA', '09'), ('ES_VALE', '10'), ('ES_EXTR', '11'),
        ('ES_GALI', '12'), ('ES_MADR', '13'), ('ES_MURC', '14'), ('ES_NAVA', '15'),
        ('ES_EUSK', '16'), ('ES_LA_R', '17')
    ) as t(region, cod_ccaa)
),
ultima as (
    select
        e.*,
        row_number() over (partition by e.cargo, e.region, e.anio order by e.periodo desc) as rn
    from {{ source('raw_genero', 'genero_eige') }} e
    where e.dataset = 'wmid_region'
)
select
    r.cod_ccaa,
    case when r.cod_ccaa = '00' then 'Conjunto de las comunidades' else t.nombre end as ccaa,
    cast(u.anio as integer) as anio,
    u.cargo,
    case u.cargo
        when 'MEMB_PARL' then 'Diputadas autonómicas'
        when 'PRES_PARL' then 'Presidencia del parlamento'
        when 'MEMB_GOV' then 'Consejeras del gobierno autonómico'
        when 'PRES_GOV' then 'Presidencia del gobierno autonómico'
    end as cargo_nombre,
    u.valor as mujeres_pct
from ultima u
join region r on r.region = u.region
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = r.cod_ccaa
where u.rn = 1
