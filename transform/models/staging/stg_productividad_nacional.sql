-- Eurostat, contabilidad nacional y demografía por país (código Eurostat) y año, en ancho.
-- Una fila por geo y año con todos los indicadores de raw.productividad_eurostat_nacional.
select
    geo,
    cast(anio as integer) as anio,
    max(valor) filter (where indicador = 'B1GQ' and unidad = 'CP_PPS_EU27_2020_HAB') as pib_hab_pps,
    max(valor) filter (where indicador = 'B1GQ' and unidad = 'PC_EU27_2020_HAB_MPPS_CP') as pib_hab_indice_ue,
    max(valor) filter (where indicador = 'NLPR_HW' and unidad = 'CP_MPPS_EU27_2020') as productividad_hora_pps,
    max(valor) filter (where indicador = 'NLPR_HW' and unidad = 'PC_EU27_2020_MPPS_CP') as productividad_hora_indice_ue,
    max(valor) filter (where indicador = 'NLPR_PER' and unidad = 'CP_MPPS_EU27_2020') as productividad_ocupado_pps,
    max(valor) filter (where indicador = 'NLPR_PER' and unidad = 'PC_EU27_2020_MPPS_CP') as productividad_ocupado_indice_ue,
    max(valor) filter (where indicador = 'RLPR_HW' and unidad = 'I20') as productividad_hora_real_i2020,
    max(valor) filter (where indicador = 'RLPR_PER' and unidad = 'I20') as productividad_ocupado_real_i2020,
    max(valor) filter (where indicador = 'HW_EMP') as horas_ocupado,
    max(valor) filter (where indicador = 'HW_HAB') as horas_hab,
    max(valor) filter (where indicador = 'EMP_HAB') as ocupados_hab_pct,
    max(valor) filter (where indicador = 'NULC_PER' and unidad = 'I20') as clu_nominal_i2020,
    max(valor) filter (where indicador = 'D1_SAL_PER' and unidad = 'EUR') as remuneracion_asalariado_eur,
    max(valor) filter (where dataset = 'nama_10_gdp' and indicador = 'B1GQ' and unidad = 'CP_MEUR') as pib_meur,
    max(valor) filter (where dataset = 'nama_10_gdp' and indicador = 'B1GQ' and unidad = 'PD20_EUR') as deflactor_pib_i2020,
    max(valor) filter (where dataset = 'nama_10_gdp' and indicador = 'P51G' and unidad = 'PC_GDP') as fbcf_pib_pct,
    max(valor) filter (where dataset = 'nama_10_an6' and indicador = 'N117G') as fbcf_propiedad_intelectual_meur,
    max(valor) filter (where indicador = 'PC_Y0_14') as poblacion_0_14_pct,
    max(valor) filter (where indicador = 'PC_Y65_MAX') as poblacion_65_mas_pct
from {{ source('raw_productividad', 'productividad_eurostat_nacional') }}
group by 1, 2
