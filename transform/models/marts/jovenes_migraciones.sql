-- Emigración e inmigración por grupo de edad y nacionalidad, España y países de comparación
-- (Eurostat migr_emi1ctz, migr_imm1ctz y migr_pop1ctz; edad en años cumplidos).
--   nacionalidad: 'Nacionales' (ciudadanos del propio país) o 'Todas'.
--   emigraciones_por_1000_hab / saldo_por_1000_hab: frente a la población de la misma edad
--     y nacionalidad a 1 de enero de ese año.
-- Para España Eurostat recoge la Estadística de migraciones del INE (bajas y altas
-- padronales): la emigración de españoles se registra cuando se dan de baja en el padrón,
-- que muchos no hacen; la cifra es un mínimo.
with m as (
    select
        dataset,
        cod_pais,
        pais,
        anio,
        citizen,
        age,
        valor
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset in ('migr_emi1ctz', 'migr_imm1ctz', 'migr_pop1ctz') and sex = 'T'
),

piv as (
    select
        cod_pais,
        pais,
        anio,
        citizen,
        age,
        max(case when dataset = 'migr_emi1ctz' then valor end) as emigraciones,
        max(case when dataset = 'migr_imm1ctz' then valor end) as inmigraciones,
        max(case when dataset = 'migr_pop1ctz' then valor end) as poblacion
    from m
    group by cod_pais, pais, anio, citizen, age
)

select
    cod_pais,
    pais,
    anio,
    case citizen when 'NAT' then 'Nacionales' else 'Todas' end as nacionalidad,
    case age
        when 'TOTAL' then 'Todas las edades'
        when 'Y_GE65' then '65 años o más'
        else replace(replace(age, 'Y', ''), '-', ' a ') || ' años'
    end as grupo_edad,
    case age
        when 'TOTAL' then 0
        when 'Y_GE65' then 65
        else cast(split_part(replace(age, 'Y', ''), '-', 1) as integer)
    end as edad_orden,
    cast(emigraciones as bigint) as emigraciones,
    cast(inmigraciones as bigint) as inmigraciones,
    cast(inmigraciones - emigraciones as bigint) as saldo,
    cast(poblacion as bigint) as poblacion,
    1000 * emigraciones / nullif(poblacion, 0) as emigraciones_por_1000_hab,
    1000 * (inmigraciones - emigraciones) / nullif(poblacion, 0) as saldo_por_1000_hab
from piv
where emigraciones is not null or inmigraciones is not null
order by cod_pais, nacionalidad, edad_orden, anio
