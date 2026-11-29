-- Deuda PDE de las administraciones públicas mes a mes desde enero de 1995 (Banco
-- de España, Boletín Estadístico, cuadro 11.b), total y por subsector, en millones
-- de euros, por habitante y por habitante en euros constantes.
-- La fila «Deuda entre administraciones» es la deuda que unas AAPP tienen de otras
-- (préstamos del FLA, bonos del Estado en el Fondo de Reserva...): se resta al
-- sumar los subsectores para llegar al total consolidado (es_consolidacion).
-- Población: padrón del año de cada mes o, si aún no se ha publicado, el último
-- disponible (anio_poblacion). Euros reales: deflactor anual del IPC (en el año en
-- curso, media de los meses publicados).
with series as (
    select
        cast(date_trunc('month', fecha) as date) as fecha,
        case serie
            when 'DMNPDE2010_P00000_PS_APU' then 'Total AAPP'
            when 'DMNPDE2010_P00000_PS_AES' then 'Estado'
            when 'DMNPDE2010_P00000_PS_AEA' then 'Organismos de la Administración central'
            when 'DMNPDE2010_P00000_PS_ACS' then 'Comunidades autónomas'
            when 'DMNPDE2010_P00000_PS_ALS' then 'Corporaciones locales'
            when 'DMNPDE2010_P00000_PS_ASG' then 'Seguridad Social'
            when 'DMNPDE2010_P00030_PS_APU' then 'Deuda entre administraciones'
        end as sector,
        valor / 1000 as deuda_meur
    from {{ source('raw_deuda', 'deuda_bde_series') }}
    where cuadro = 'be11b'
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
),

base as (
    select
        s.*,
        cast(year(s.fecha) as integer) as anio,
        cast(month(s.fecha) as integer) as mes,
        least(cast(year(s.fecha) as integer), (select max(anio) from poblacion)) as anio_poblacion
    from series s
    where s.sector is not null and s.fecha >= date '1995-01-01'
)

select
    b.fecha,
    b.anio,
    b.mes,
    b.sector,
    case b.sector
        when 'Total AAPP' then 0 when 'Estado' then 1 when 'Organismos de la Administración central' then 2
        when 'Comunidades autónomas' then 3 when 'Corporaciones locales' then 4 when 'Seguridad Social' then 5
        else 6 end as orden,
    b.sector = 'Deuda entre administraciones' as es_consolidacion,
    b.deuda_meur,
    b.deuda_meur * 1e6 / p.poblacion as deuda_eur_hab,
    b.deuda_meur * 1e6 / p.poblacion * d.factor as deuda_eur_hab_real,
    case when p.poblacion is not null then b.anio_poblacion end as anio_poblacion,
    d.anio_base
from base b
left join poblacion p on p.anio = b.anio_poblacion
left join {{ ref('deflactor') }} d on d.anio = b.anio
order by b.fecha, orden
