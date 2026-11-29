-- PIB por habitante, productividad, horas y empleo por comunidad autónoma y año (Eurostat,
-- cuentas regionales NUTS 2, que toma la Contabilidad Regional del INE), desde 2000, con España.
--   pib_hab_pps / pib_hab_indice_ue: PIB por habitante en PPS e índice UE-27 = 100 (Eurostat).
--   pib_hab_indice_espana: PIB por habitante en % de la media española del mismo año.
--   pib_hab_eur_real: PIB por habitante en euros constantes (deflactor del IPC de España).
--   productividad_hora_pps / productividad_ocupado_pps: PIB en PPS por hora trabajada y por ocupado
--     (cociente de nama_10r_2gdp entre nama_10r_2emhrw y nama_10r_3empers); *_indice_espana, en %
--     de la media española del mismo año.
--   horas_ocupado: horas trabajadas al año por ocupado.
--   tasa_empleo_15_64_pct: ocupados (por lugar de trabajo) por 100 personas de 15 a 64 años
--     residentes; en Madrid la eleva el empleo de quienes viven en las Castillas.
--   poblacion_15_64_pct: población de 15 a 64 años en % del total a 1 de enero (demo_r_pjanaggr3).
with nuts (geo, cod) as (
    values
        ('ES', '00'), ('ES11', '12'), ('ES12', '03'), ('ES13', '06'), ('ES21', '16'), ('ES22', '15'),
        ('ES23', '17'), ('ES24', '02'), ('ES30', '13'), ('ES41', '07'), ('ES42', '08'), ('ES43', '11'),
        ('ES51', '09'), ('ES52', '10'), ('ES53', '04'), ('ES61', '01'), ('ES62', '14'), ('ES63', '18'),
        ('ES64', '19'), ('ES70', '05')
),

ancho as (
    select
        geo,
        cast(anio as integer) as anio,
        max(valor) filter (where dataset = 'nama_10r_2gdp' and unidad = 'MIO_PPS_EU27_2020') as pib_mpps,
        max(valor) filter (where dataset = 'nama_10r_2gdp' and unidad = 'PPS_EU27_2020_HAB') as pib_hab_pps,
        max(valor) filter (where dataset = 'nama_10r_2gdp' and unidad = 'PPS_HAB_EU27_2020') as pib_hab_indice_ue,
        max(valor) filter (where dataset = 'nama_10r_2gdp' and unidad = 'EUR_HAB') as pib_hab_eur,
        max(valor) filter (where dataset = 'nama_10r_2emhrw') as horas_miles,
        max(valor) filter (where dataset = 'nama_10r_3empers') as ocupados_miles,
        max(valor) filter (where dataset = 'nama_10r_3popgdp') as poblacion_media_miles,
        max(valor) filter (where dataset = 'demo_r_pjanaggr3' and indicador = 'TOTAL') as poblacion_1ene,
        max(valor) filter (where dataset = 'demo_r_pjanaggr3' and indicador = 'Y15-64') as poblacion_15_64_1ene
    from {{ source('raw_productividad', 'productividad_eurostat_regional') }}
    where geo like 'ES%'
    group by 1, 2
),

calc as (
    select
        n.cod,
        a.anio,
        a.pib_hab_pps,
        a.pib_hab_indice_ue,
        a.pib_hab_eur,
        a.pib_mpps * 1000 / nullif(a.horas_miles, 0) as productividad_hora_pps,
        a.pib_mpps * 1000 / nullif(a.ocupados_miles, 0) as productividad_ocupado_pps,
        a.horas_miles / nullif(a.ocupados_miles, 0) as horas_ocupado,
        100 * a.ocupados_miles / nullif(a.poblacion_media_miles, 0) as ocupados_hab_pct,
        100 * a.poblacion_15_64_1ene / nullif(a.poblacion_1ene, 0) as poblacion_15_64_pct,
        a.ocupados_miles,
        a.poblacion_media_miles
    from ancho a
    join nuts n using (geo)
    where a.pib_mpps is not null
),

esp as (
    select anio, pib_hab_pps as e_pib, productividad_hora_pps as e_hora, productividad_ocupado_pps as e_ocup
    from calc where cod = '00'
)

select
    case when c.cod = '00' then 'pais' else 'ccaa' end as nivel,
    c.cod,
    t.nombre,
    c.anio,
    c.pib_hab_pps,
    c.pib_hab_indice_ue,
    100 * c.pib_hab_pps / nullif(e.e_pib, 0) as pib_hab_indice_espana,
    c.pib_hab_eur,
    c.pib_hab_eur * d.factor as pib_hab_eur_real,
    d.anio_base,
    c.productividad_hora_pps,
    100 * c.productividad_hora_pps / nullif(e.e_hora, 0) as productividad_hora_indice_espana,
    c.productividad_ocupado_pps,
    100 * c.productividad_ocupado_pps / nullif(e.e_ocup, 0) as productividad_ocupado_indice_espana,
    c.horas_ocupado,
    c.ocupados_hab_pct,
    c.poblacion_15_64_pct,
    100 * c.ocupados_hab_pct / nullif(c.poblacion_15_64_pct, 0) as tasa_empleo_15_64_pct,
    c.ocupados_miles,
    c.poblacion_media_miles
from calc c
join esp e using (anio)
join {{ ref('territorios') }} t
  on t.cod = c.cod and t.nivel = case when c.cod = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = c.anio
order by c.cod, c.anio
