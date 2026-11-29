-- Series del INE del tema Jóvenes, con la fecha convertida (epoch ms -> DATE) y el
-- nombre de la serie partido por «. ». Las celdas de poca fiabilidad de la Encuesta
-- de estructura salarial llegan con signo negativo: se guarda el valor absoluto y la
-- marca baja_fiabilidad.
select
    tabla,
    serie,
    -- Tempus da medianoche de Madrid en UTC (día anterior a las 22 o 23 h): +12 h
    cast(to_timestamp(fecha / 1000 + 43200) as date) as fecha,
    cast(anyo as integer) as anio,
    abs(valor) as valor,
    valor < 0 as baja_fiabilidad,
    trim(split_part(serie, '. ', 1)) as d1,
    trim(split_part(serie, '. ', 2)) as d2,
    trim(split_part(serie, '. ', 3)) as d3,
    trim(split_part(serie, '. ', 4)) as d4,
    trim(split_part(serie, '. ', 5)) as d5
from {{ source('raw_jovenes', 'jovenes_ine') }}
where valor is not null
