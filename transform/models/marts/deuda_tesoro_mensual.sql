-- Coste y plazo de la deuda del Estado mes a mes (Tesoro Público, estadísticas
-- mensuales de la deuda del Estado), desde enero de 2001:
--   tipo_medio_viva_pct: tipo de interés medio de la deuda del Estado en
--     circulación a fin de mes (TIR de emisión de la deuda viva; en préstamos, tipo
--     de la última renovación);
--   tipo_nuevas_emisiones_pct: tipo efectivo medio de lo emitido en el mes (NULL
--     si no hubo emisiones);
--   vida_media_anios: vida media de la deuda del Estado (propia y asumida) a fin
--     de mes. El Tesoro solo publica el dato mensual de los dos últimos años; de
--     2007 a los anteriores, el de fin de año, que se pone en diciembre.
-- Si un mes aparece en el fichero vigente y en el histórico, gana el vigente.
with t as (
    select
        indicador,
        cast(anio as integer) as anio,
        cast(coalesce(mes, 12) as integer) as mes,
        valor,
        mes is null as es_anual,
        fichero not like 'historico%' as es_vigente
    from {{ source('raw_deuda', 'deuda_tesoro') }}
),

-- dato mensual; para vida media y tipo medio sirve el de fin de año como diciembre
elegido as (
    select indicador, anio, mes, valor
    from t
    where not (es_anual and indicador = 'tipo_nuevas_emisiones_pct')
    qualify row_number() over (
        partition by indicador, anio, mes
        order by es_anual, es_vigente desc
    ) = 1
)

select
    make_date(anio, mes, 1) as fecha,
    anio,
    mes,
    max(case when indicador = 'tipo_medio_viva_pct' then valor end) as tipo_medio_viva_pct,
    max(case when indicador = 'tipo_nuevas_emisiones_pct' then valor end) as tipo_nuevas_emisiones_pct,
    max(case when indicador = 'vida_media_anios' then valor end) as vida_media_anios
from elegido
group by anio, mes
order by anio, mes
