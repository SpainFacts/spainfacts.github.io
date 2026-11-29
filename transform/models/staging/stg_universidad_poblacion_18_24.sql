-- Población de 18 a 24 años a 1 de enero por España y comunidad (Eurostat demo_r_d2jan,
-- regiones NUTS 2 traducidas a códigos INE de comunidad). Sin Ceuta ni Melilla (no tienen
-- universidad propia: sus campus son de la Universidad de Granada).
select
    cast(anio as integer) as anio,
    case when geo = 'ES' then 'pais' else 'ccaa' end as nivel,
    case geo
        when 'ES' then '00' when 'ES61' then '01' when 'ES24' then '02' when 'ES12' then '03'
        when 'ES53' then '04' when 'ES70' then '05' when 'ES13' then '06' when 'ES41' then '07'
        when 'ES42' then '08' when 'ES51' then '09' when 'ES52' then '10' when 'ES43' then '11'
        when 'ES11' then '12' when 'ES30' then '13' when 'ES62' then '14' when 'ES22' then '15'
        when 'ES21' then '16' when 'ES23' then '17'
    end as cod,
    sum(poblacion) as poblacion_18_24
from {{ source('raw_universidad', 'universidad_eurostat_poblacion') }}
group by 1, 2, 3
having count(*) = 7
