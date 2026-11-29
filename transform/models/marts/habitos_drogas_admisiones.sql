-- Admisiones a tratamiento por abuso o dependencia de sustancias psicoactivas según la droga
-- principal, España 2019-2023 (OEDA, Indicador Admisiones a tratamiento), con la tasa por
-- 100.000 habitantes. es_grupo marca los grupos que suman subtipos (Cocaína = polvo + base;
-- Opioides = heroína + metadona + otros; Estimulantes) y los totales: no sumar filas de
-- distinto nivel.
select
    cast(o.anio as integer) as anio,
    o.categoria as droga,
    o.categoria in ('Cocaína', 'Opioides', 'Estimulantes', 'Total drogas ilegales', 'Total drogas ilegales y alcohol') as es_grupo,
    o.categoria like 'Total%' as es_total,
    cast(o.valor as integer) as admisiones,
    round(100000.0 * o.valor / p.poblacion, 2) as admisiones_por_100k_hab
from {{ source('raw_habitos', 'habitos_oeda') }} o
left join {{ ref('poblacion_paises') }} p on p.cod_pais = 'ES' and p.anio = o.anio
where o.tabla = '2.1.4' and o.valor is not null
