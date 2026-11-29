-- Cuentas distributivas de la riqueza del BCE (DWA): fecha (primer día del trimestre),
-- país ISO2 (I10, la zona euro con su composición actual, pasa a EA) y factor del
-- deflactor del país (IPCA de Eurostat, ref('deflactor_paises')) para euros constantes.
with crudo as (
    select
        case when area = 'I10' then 'EA' else area end as cod_pais,
        periodo,
        cast(substr(periodo, 1, 4) as integer) as anio,
        cast(substr(periodo, 7, 1) as integer) as trimestre,
        lado,
        instrumento,
        grupo,
        unidad,
        valor
    from {{ source('raw_riqueza', 'riqueza_dwa') }}
)

select
    c.cod_pais,
    p.pais,
    make_date(c.anio, (c.trimestre - 1) * 3 + 1, 1) as fecha,
    c.anio,
    c.trimestre,
    c.lado,
    c.instrumento,
    c.grupo,
    c.unidad,
    c.valor,
    d.factor,
    d.anio_base
from crudo c
left join {{ ref('paises_iso') }} p on p.cod_pais = c.cod_pais
left join {{ ref('deflactor_paises') }} d on d.cod_pais = c.cod_pais and d.anio = c.anio
