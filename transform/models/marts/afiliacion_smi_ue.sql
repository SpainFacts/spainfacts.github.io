-- Salario mínimo mensual de los países europeos (Eurostat, earn_mw_cur), semestral desde 1999.
-- Eurostat lo expresa en 12 mensualidades: el SMI español de 14 pagas se multiplica por 14/12.
--   fecha: 1 de enero (semestre 1) o 1 de julio (semestre 2); valor vigente el primer día.
--   smi_eur: euros corrientes (países sin euro, al tipo de cambio de Eurostat).
--   smi_pps: en estándar de poder de compra (PPS), que descuenta las diferencias de precios entre
--     países: compara lo que se puede comprar con el salario mínimo.
--   smi_eur_real: smi_eur x factor del IPCA de cada país (main.deflactor_paises), euros constantes
--     del año base; NULL si el año aún no tiene IPCA anual.
--   Países sin salario mínimo legal general (Italia, Austria, Dinamarca, Finlandia, Suecia) no
--   aparecen.
with base as (
    select
        geo,
        cast(left(periodo, 4) as integer) as anio,
        cast(right(periodo, 1) as integer) as semestre,
        max(valor) filter (where moneda = 'EUR') as smi_eur,
        max(valor) filter (where moneda = 'PPS') as smi_pps
    from {{ source('raw_afiliacion', 'afiliacion_eu_smi') }}
    group by 1, 2, 3
)

select
    p.cod_pais,
    p.pais,
    make_date(b.anio, case when b.semestre = 1 then 1 else 7 end, 1) as fecha,
    b.anio,
    b.semestre,
    b.smi_eur,
    b.smi_pps,
    b.smi_eur * d.factor as smi_eur_real,
    d.anio_base
from base b
join {{ ref('paises_iso') }} p on p.eurostat = b.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = b.anio
where b.smi_eur is not null or b.smi_pps is not null
order by p.cod_pais, fecha
