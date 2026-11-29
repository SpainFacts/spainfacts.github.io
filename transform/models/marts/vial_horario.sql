-- Accidentes con víctimas, fallecidos a 30 días y heridos hospitalizados por día de la semana y
-- hora del accidente (microdatos de la DGT, desde 2016). Hora 0 = de 0:00 a 0:59.
select
    cast(anio as integer) as anio,
    cast(dia_semana as integer) as dia_semana,
    case cast(dia_semana as integer)
        when 1 then 'Lunes' when 2 then 'Martes' when 3 then 'Miércoles' when 4 then 'Jueves'
        when 5 then 'Viernes' when 6 then 'Sábado' when 7 then 'Domingo'
    end as dia,
    cast(hora as integer) as hora,
    sum(accidentes) as accidentes,
    sum(fallecidos) as fallecidos,
    sum(heridos_hospitalizados) as heridos_hospitalizados
from {{ source('raw_vial', 'vial_micro_tiempo') }}
where hora between 0 and 23 and dia_semana between 1 and 7
group by 1, 2, 3, 4
order by 1, 2, 4
