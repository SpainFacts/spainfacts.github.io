-- Hogares por régimen de tenencia de la vivienda y edad de la persona de referencia
-- (INE, Encuesta de condiciones de vida, tabla 9994, ambos sexos, total nacional), en %
-- de los hogares de cada grupo de edad. Desde 2004; la propiedad con y sin hipoteca se
-- separa desde 2008. «Cesión» = vivienda cedida gratis (por familiares, empresa...).
-- El año es el de la encuesta.
select
    anio,
    d2 as grupo_edad,
    case
        when d2 = 'Total' then 0
        else cast(regexp_extract(d2, '(\d+)', 1) as integer)
    end as edad_orden,
    d4 as regimen,
    case d4
        when 'Propiedad' then 1
        when 'Propiedad sin hipoteca' then 2
        when 'Propiedad con hipoteca' then 3
        when 'Alquiler a precio de mercado' then 4
        when 'Alquiler inferior al precio de mercado' then 5
        when 'Cesión' then 6
    end as regimen_orden,
    d4 in ('Propiedad sin hipoteca', 'Propiedad con hipoteca', 'Alquiler a precio de mercado',
           'Alquiler inferior al precio de mercado', 'Cesión') as es_desglose,
    valor as hogares_pct
from {{ ref('stg_jovenes_ine') }}
where tabla = '9994'
  and d1 = 'Ambos sexos'
  and d3 = 'Total Nacional'
order by anio, edad_orden, regimen_orden
