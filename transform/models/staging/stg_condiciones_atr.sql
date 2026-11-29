-- Accidentes de trabajo (anuarios del Ministerio de Trabajo): una cifra por clave,
-- la del anuario más reciente que la publica (los anuarios revisan los años anteriores).
with base as (
    select
        dimension,
        nivel,
        cod,
        cast(anio as integer) as anio,
        ambito,
        medida,
        valor,
        anuario,
        row_number() over (
            partition by dimension, nivel, cod, anio, ambito, medida
            order by anuario desc
        ) as orden
    from {{ source('raw_condiciones', 'condiciones_anuario_atr') }}
)
select dimension, nivel, cod, anio, ambito, medida, valor, anuario
from base
where orden = 1
