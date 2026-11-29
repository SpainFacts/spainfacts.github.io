-- Tipos de interés mensuales que pagan las familias por sus hipotecas (BCE, estadística
-- MIR de tipos de interés de las entidades de crédito, operaciones nuevas) y euríbor a
-- 12 meses (media mensual, BCE), en %.
--   hipotecas_coste: coste de financiación de los préstamos nuevos para vivienda (media
--     de todos los plazos de fijación, ponderada por volumen) en España, Alemania,
--     Francia, Italia, Portugal y la zona euro;
--   hipotecas_variable: España, tipo variable o fijado hasta un año;
--   hipotecas_fijo_10: España, tipo fijado a más de diez años;
--   euribor_12m: zona euro, desde 1999 (antes, el BCE da una serie reconstruida).
with crudo as (
    select
        serie,
        case when area = 'U2' then 'EA' else area end as cod_pais,
        cast(substr(periodo, 1, 4) as integer) as anio,
        cast(substr(periodo, 6, 2) as integer) as mes,
        valor
    from {{ source('raw_riqueza', 'riqueza_tipos_interes') }}
)

select
    c.serie as serie_id,
    case c.serie
        when 'hipotecas_coste' then 'Hipotecas nuevas: tipo medio'
        when 'hipotecas_variable' then 'Hipotecas nuevas a tipo variable (fijado hasta un año)'
        when 'hipotecas_fijo_10' then 'Hipotecas nuevas a tipo fijo (más de diez años)'
        when 'euribor_12m' then 'Euríbor a 12 meses'
    end as serie,
    c.cod_pais,
    p.pais,
    make_date(c.anio, c.mes, 1) as fecha,
    c.anio,
    c.mes,
    c.valor as tipo_pct
from crudo c
left join {{ ref('paises_iso') }} p on p.cod_pais = c.cod_pais
where not (c.serie = 'euribor_12m' and c.anio < 1999)
order by serie_id, c.cod_pais, fecha
