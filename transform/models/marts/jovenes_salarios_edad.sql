-- Ganancia media anual por trabajador por sexo y grupo de edad quinquenal (INE, Encuesta
-- anual de estructura salarial, tabla 28189, total nacional, 2008-), en euros corrientes y
-- en euros constantes del año base (IPC del INE, ref('deflactor')).
--   salario_relativo_total_pct: frente a la media de todas las edades del mismo sexo y año.
--   salario_relativo_50_54_pct: frente al grupo de 50 a 54 años del mismo sexo y año.
--   indice_real_2008 (elaboración propia): salario real del grupo frente al del mismo grupo
--     en 2008 (=100). Para el grupo de 25 a 29 años, cada año es una generación distinta
--     (nacidos unos 27 años antes): el índice compara el salario real con que empieza cada
--     generación.
--   baja_fiabilidad: el INE marca la celda como poco fiable (muestra pequeña).
with s as (
    select
        anio,
        d1 as sexo,
        d2 as grupo_edad,
        case
            when d2 = 'Todas las edades' then 0
            when d2 like 'Menos de%' then 1
            else cast(regexp_extract(d2, '(\d+)', 1) as integer)
        end as edad_desde,
        valor as salario_medio_eur,
        baja_fiabilidad
    from {{ ref('stg_jovenes_ine') }}
    where tabla = '28189'
      and d3 = 'Dato base'
      and d4 = 'Total Nacional'
),

r as (
    select
        s.*,
        s.salario_medio_eur * d.factor as salario_medio_eur_real,
        d.anio_base
    from s
    left join {{ ref('deflactor') }} as d on d.anio = s.anio
)

select
    r.anio,
    r.sexo,
    r.grupo_edad,
    r.edad_desde as edad_orden,
    r.salario_medio_eur,
    r.salario_medio_eur_real,
    r.anio_base,
    r.baja_fiabilidad,
    100 * r.salario_medio_eur / t.salario_medio_eur as salario_relativo_total_pct,
    100 * r.salario_medio_eur / m.salario_medio_eur as salario_relativo_50_54_pct,
    100 * r.salario_medio_eur_real / b.salario_medio_eur_real as indice_real_2008
from r
left join r as t on t.anio = r.anio and t.sexo = r.sexo and t.edad_desde = 0
left join r as m on m.anio = r.anio and m.sexo = r.sexo and m.edad_desde = 50
left join r as b on b.anio = 2008 and b.sexo = r.sexo and b.edad_desde = r.edad_desde
order by r.sexo, r.edad_desde, r.anio
