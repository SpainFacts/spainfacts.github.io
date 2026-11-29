-- Indicadores en porcentaje por grupo de edad, país y año (Eurostat), en formato largo.
--   paro                     une_rt_a, tasa de paro (% de la población activa)
--   temporalidad             lfsa_etpgan, % de asalariados con contrato temporal
--   parcialidad_involuntaria lfsa_eppgai, % del empleo a tiempo parcial que no encuentra
--                            uno a tiempo completo
--   sobrecualificacion       lfsa_eoqgan, % de titulados superiores ocupados en empleos
--                            que no requieren ese nivel
--   riesgo_pobreza           ilc_li02, renta equivalente < 60 % de la mediana nacional
--   sobrecarga_vivienda      ilc_lvho07a, gasto en vivienda > 40 % de la renta disponible
-- es_total marca el grupo que hace de referencia (todas las edades o 15-64/15-74/20-64).
-- Encuestas de ingresos (EU-SILC): el año es el de la encuesta; la renta, la del año anterior.
with base as (
    select
        cod_pais,
        pais,
        anio,
        age,
        valor,
        case dataset
            when 'une_rt_a' then 'paro'
            when 'lfsa_etpgan' then 'temporalidad'
            when 'lfsa_eppgai' then 'parcialidad_involuntaria'
            when 'lfsa_eoqgan' then 'sobrecualificacion'
            when 'ilc_li02' then 'riesgo_pobreza'
            when 'ilc_lvho07a' then 'sobrecarga_vivienda'
        end as indicador
    from {{ ref('stg_jovenes_eurostat') }}
    where sex = 'T'
      and (
            (dataset = 'une_rt_a' and unit = 'PC_ACT')
         or (dataset = 'lfsa_etpgan' and citizen = 'TOTAL')
         or (dataset = 'lfsa_eppgai')
         or (dataset = 'lfsa_eoqgan' and citizen = 'TOTAL')
         or (dataset = 'ilc_li02' and unit = 'PC' and rskpovth = 'B_60' and statinfo = 'MED_EI')
         or (dataset = 'ilc_lvho07a' and rskpovth = 'TOTAL')
      )
)

select
    cod_pais,
    pais,
    anio,
    indicador,
    case indicador
        when 'paro' then 'Tasa de paro'
        when 'temporalidad' then 'Asalariados con contrato temporal'
        when 'parcialidad_involuntaria' then 'Parcialidad involuntaria'
        when 'sobrecualificacion' then 'Titulados sobrecualificados'
        when 'riesgo_pobreza' then 'Riesgo de pobreza'
        when 'sobrecarga_vivienda' then 'Sobrecarga del coste de la vivienda'
    end as indicador_nombre,
    age as cod_edad,
    {{ jovenes_edad_nombre('age') }} as grupo_edad,
    {{ jovenes_edad_orden('age') }} as edad_orden,
    {{ jovenes_es_total('age') }} as es_total,
    valor as valor_pct
from base
order by cod_pais, indicador, anio, edad_orden
