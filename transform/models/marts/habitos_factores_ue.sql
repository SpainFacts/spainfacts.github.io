-- Factores de riesgo y salud mental en la Encuesta Europea de Salud (EHIS, Eurostat; oleadas
-- 2014 y 2019) por país, sexo, edad y nivel de estudios (ISCED 2011), más la serie de obesidad
-- de los adultos (sdg_02_10, 2008-). Porcentaje de la población de cada grupo.
with e as (
    select
        dataset, geo, anio, valor,
        coalesce(sex, 'T') as sex,
        coalesce(age, 'Y_GE18') as age,
        coalesce(isced11, 'TOTAL') as isced11,
        case
            when dataset = 'hlth_ehis_sk1e' and smoking = 'SM_DAY' then 'fumadores_diarios'
            when dataset = 'hlth_ehis_sk1e' and smoking = 'SM_CUR' then 'fumadores'
            when dataset = 'hlth_ehis_bm1e' and bmi = 'BMI_GE30' then 'obesidad'
            when dataset = 'hlth_ehis_bm1e' and bmi = 'BMI_GE25' then 'exceso_peso'
            when dataset = 'hlth_ehis_al1e' and frequenc = 'DAY' then 'alcohol_diario'
            when dataset = 'hlth_ehis_al1e' and frequenc = 'WEEK' then 'alcohol_semanal'
            when dataset = 'hlth_ehis_pe9e' then 'actividad_aerobica'
            when dataset = 'hlth_ehis_fv3e' then 'fruta_verdura_5'
            when dataset = 'hlth_ehis_mh1e' and hlth_pb = 'DPR' then 'sintomas_depresivos'
            when dataset = 'hlth_ehis_mh1e' and hlth_pb = 'DPR_MJR' then 'depresion_mayor'
            when dataset = 'hlth_ehis_cd1e' then 'depresion_cronica'
            when dataset = 'sdg_02_10' then 'obesidad_serie'
        end as indicador
    from {{ source('raw_habitos', 'habitos_eurostat') }}
    where dataset like 'hlth_ehis%' or dataset = 'sdg_02_10'
)

select
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    e.indicador,
    case e.indicador
        when 'fumadores_diarios' then 'Fumadores diarios'
        when 'fumadores' then 'Fumadores (diarios u ocasionales)'
        when 'obesidad' then 'Obesidad (IMC 30 o más)'
        when 'exceso_peso' then 'Sobrepeso u obesidad (IMC 25 o más)'
        when 'alcohol_diario' then 'Beben alcohol a diario'
        when 'alcohol_semanal' then 'Beben alcohol cada semana (no a diario)'
        when 'actividad_aerobica' then 'Hacen 150 minutos semanales de actividad aeróbica'
        when 'fruta_verdura_5' then 'Comen 5 raciones de fruta y verdura al día'
        when 'sintomas_depresivos' then 'Síntomas depresivos'
        when 'depresion_mayor' then 'Síntomas depresivos mayores'
        when 'depresion_cronica' then 'Depresión crónica declarada'
        when 'obesidad_serie' then 'Obesidad de los adultos (serie)'
    end as indicador_nombre,
    case e.sex when 'T' then 'Ambos sexos' when 'M' then 'Hombres' when 'F' then 'Mujeres' end as sexo,
    e.age as cod_edad,
    case e.age
        when 'TOTAL' then '15 años o más'
        when 'Y_GE18' then '18 años o más'
        when 'Y15-64' then 'De 15 a 64 años'
        when 'Y25-64' then 'De 25 a 64 años'
        when 'Y15-24' then 'De 15 a 24 años'
        when 'Y_GE65' then '65 años o más'
    end as edad,
    case e.isced11
        when 'TOTAL' then 'Total'
        when 'ED0-2' then 'Básico e inferior'
        when 'ED3_4' then 'Intermedio'
        when 'ED5-8' then 'Superior'
    end as nivel_estudios,
    case e.isced11 when 'TOTAL' then 0 when 'ED0-2' then 1 when 'ED3_4' then 2 else 3 end as estudios_orden,
    e.valor as valor_pct
from e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.indicador is not null
