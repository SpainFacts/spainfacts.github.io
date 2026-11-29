-- Defunciones por exposición a fuerzas de la naturaleza (CIE-10 X30-X39) por país, año y
-- fenómeno, con su tasa por millón de habitantes. Fuente: OMS, WHO Mortality Database (para
-- España, los datos de la estadística de defunciones según la causa de muerte del INE). Solo
-- países y años con estadística de causas de muerte enviada a la OMS; un fenómeno sin ninguna
-- defunción ese año vale 0. Población: Eurostat (ref('poblacion_paises')).
with anios as (
    select cast(anio as integer) as anio, cod_pais
    from {{ source('raw_catastrofes', 'catastrofes_oms_totales') }}
    where defunciones_todas_causas > 0
),

malla as (
    select a.anio, a.cod_pais, c.causa_cie, c.fenomeno, c.orden
    from anios a
    cross join {{ ref('catastrofes_causas_cie') }} c
),

def as (
    select cast(anio as integer) as anio, cod_pais, causa_cie, sum(defunciones) as defunciones
    from {{ source('raw_catastrofes', 'catastrofes_oms_defunciones') }}
    group by 1, 2, 3
)

select
    m.anio,
    m.cod_pais,
    p.pais,
    m.causa_cie,
    m.fenomeno,
    m.orden,
    coalesce(d.defunciones, 0) as defunciones,
    pob.poblacion,
    coalesce(d.defunciones, 0) * 1e6 / pob.poblacion as defunciones_por_millon_hab
from malla m
join {{ ref('paises_iso') }} p on p.cod_pais = m.cod_pais
left join def d on d.anio = m.anio and d.cod_pais = m.cod_pais and d.causa_cie = m.causa_cie
left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = m.cod_pais and pob.anio = m.anio
order by m.cod_pais, m.anio, m.orden
