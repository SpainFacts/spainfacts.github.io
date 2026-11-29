-- Renta neta equivalente mediana por grupo de edad, país y año (Eurostat ilc_di03, EU-SILC),
-- en euros corrientes y en euros constantes del año base (IPCA de cada país,
-- ref('deflactor_paises')). renta_relativa_pct: la del grupo frente a la de toda la población
-- del mismo país y año (100 = igual). El año es el de la encuesta; la renta, la del año anterior.
-- Países fuera del euro: Eurostat convierte a euros con el tipo de cambio medio, así que su
-- serie real mezcla inflación y tipo de cambio (la página compara sobre todo países del euro).
with r as (
    select cod_pais, pais, anio, age, valor as renta_mediana_eur
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset = 'ilc_di03' and sex = 'T' and unit = 'EUR' and statinfo = 'MED_EI'
)

select
    r.cod_pais,
    r.pais,
    r.anio,
    r.age as cod_edad,
    {{ jovenes_edad_nombre('r.age') }} as grupo_edad,
    {{ jovenes_edad_orden('r.age') }} as edad_orden,
    r.renta_mediana_eur,
    r.renta_mediana_eur * d.factor as renta_mediana_eur_real,
    d.anio_base,
    100 * r.renta_mediana_eur / t.renta_mediana_eur as renta_relativa_pct
from r
left join {{ ref('deflactor_paises') }} as d on d.cod_pais = r.cod_pais and d.anio = r.anio
left join r as t on t.cod_pais = r.cod_pais and t.anio = r.anio and t.age = 'TOTAL'
order by 1, 3, 6
