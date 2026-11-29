-- Productividad, empleo, horas e inversión por país europeo y año (Eurostat), desde 1995.
--   pib_hab_*: PIB por habitante en estándares de poder de compra (PPS) e índice UE-27 = 100.
--   productividad_hora_* / productividad_ocupado_*: PIB por hora trabajada y por ocupado en
--     PPS corrientes e índice UE-27 = 100 (nama_10_lp_ulc, NLPR_HW / NLPR_PER).
--   productividad_*_real_i1995: productividad real (volumen) con 1995 = 100 (RLPR_HW / RLPR_PER,
--     rebasado desde 2020 = 100).
--   horas_ocupado, horas_hab: horas trabajadas al año por ocupado y por habitante.
--   ocupados_hab_pct: ocupados (contabilidad nacional, concepto interior) por 100 habitantes.
--   poblacion_15_64_pct: población de 15 a 64 años en % del total a 1 de enero
--     (100 - PC_Y0_14 - PC_Y65_MAX de demo_pjanind).
--   tasa_empleo_15_64_pct: ocupados de contabilidad nacional por 100 personas de 15 a 64 años;
--     no es la tasa de empleo de la EPA (cuenta a los ocupados de cualquier edad y a los no
--     residentes que trabajan en el país).
--   fbcf_pib_pct: formación bruta de capital fijo en % del PIB; propiedad_intelectual_pib_pct:
--     FBCF en productos de la propiedad intelectual (I+D, software, bases de datos) en % del PIB.
--   clu_nominal_i2000, remuneracion_*_i2000, productividad_ocupado_real_i2000: índices 2000 = 100
--     para comparar salarios y productividad. remuneracion_real_i2000 deflacta la remuneración por
--     asalariado con el IPCA del país (deflactor_paises); remuneracion_deflactor_pib_i2000 con el
--     deflactor del PIB (salario «de producto», el que mira la empresa).
--   remuneracion_asalariado_eur_real: remuneración por asalariado (sueldo + cotizaciones sociales
--     a cargo del empleador) en euros constantes del año base del IPCA del país.
with base as (
    select * from {{ ref('stg_productividad_nacional') }}
    where anio >= 1995
),

ref95 as (
    select geo,
        max(productividad_hora_real_i2020) filter (where anio = 1995) as hora95,
        max(productividad_ocupado_real_i2020) filter (where anio = 1995) as ocup95
    from base group by 1
),

def as (
    select d.cod_pais, p.eurostat as geo, d.anio, d.factor, d.anio_base
    from {{ ref('deflactor_paises') }} d
    join {{ ref('paises_iso') }} p on p.cod_pais = d.cod_pais
),

calc as (
    select
        b.*,
        100 * b.productividad_hora_real_i2020 / nullif(r.hora95, 0) as productividad_hora_real_i1995,
        100 * b.productividad_ocupado_real_i2020 / nullif(r.ocup95, 0) as productividad_ocupado_real_i1995,
        100 - b.poblacion_0_14_pct - b.poblacion_65_mas_pct as poblacion_15_64_pct,
        b.remuneracion_asalariado_eur * d.factor as remuneracion_asalariado_eur_real,
        d.anio_base,
        100 * b.fbcf_propiedad_intelectual_meur / nullif(b.pib_meur, 0) as propiedad_intelectual_pib_pct,
        b.remuneracion_asalariado_eur / nullif(b.deflactor_pib_i2020, 0) as remuneracion_deflactor_pib
    from base b
    left join ref95 r using (geo)
    left join def d on d.geo = b.geo and d.anio = b.anio
),

ref00 as (
    select geo,
        max(clu_nominal_i2020) filter (where anio = 2000) as clu00,
        max(remuneracion_asalariado_eur_real) filter (where anio = 2000) as rem_real00,
        max(remuneracion_deflactor_pib) filter (where anio = 2000) as rem_pib00,
        max(productividad_ocupado_real_i2020) filter (where anio = 2000) as prod00,
        max(remuneracion_asalariado_eur) filter (where anio = 2000) as rem00
    from calc group by 1
)

select
    p.cod_pais,
    p.pais,
    c.geo = 'EU27_2020' as es_ue,
    c.anio,
    c.pib_hab_pps,
    c.pib_hab_indice_ue,
    c.productividad_hora_pps,
    c.productividad_hora_indice_ue,
    c.productividad_ocupado_pps,
    c.productividad_ocupado_indice_ue,
    c.productividad_hora_real_i1995,
    c.productividad_ocupado_real_i1995,
    c.horas_ocupado,
    c.horas_hab,
    c.ocupados_hab_pct,
    c.poblacion_15_64_pct,
    100 * c.ocupados_hab_pct / nullif(c.poblacion_15_64_pct, 0) as tasa_empleo_15_64_pct,
    c.fbcf_pib_pct,
    c.propiedad_intelectual_pib_pct,
    100 * c.clu_nominal_i2020 / nullif(r.clu00, 0) as clu_nominal_i2000,
    100 * c.remuneracion_asalariado_eur / nullif(r.rem00, 0) as remuneracion_nominal_i2000,
    100 * c.remuneracion_asalariado_eur_real / nullif(r.rem_real00, 0) as remuneracion_real_i2000,
    100 * c.remuneracion_deflactor_pib / nullif(r.rem_pib00, 0) as remuneracion_deflactor_pib_i2000,
    100 * c.productividad_ocupado_real_i2020 / nullif(r.prod00, 0) as productividad_ocupado_real_i2000,
    c.remuneracion_asalariado_eur,
    c.remuneracion_asalariado_eur_real,
    c.anio_base
from calc c
left join ref00 r using (geo)
join {{ ref('paises_iso') }} p on p.eurostat = c.geo
where c.pib_hab_pps is not null or c.productividad_hora_pps is not null
order by p.cod_pais, c.anio
