-- Uso de internet, compras en línea, competencias digitales, relación con la administración
-- por internet y hogares con internet, por país de la UE y grupo de población (Eurostat,
-- encuesta TIC en hogares). Porcentaje de las personas de 16 a 74 años de cada grupo
-- (los de 75 y más, su propio grupo) o, en hogares_internet, de los hogares.
-- Compras: isoc_ec_ibuy hasta 2019 e isoc_ec_ib20 desde 2020 (si coinciden, manda la nueva).
-- Administración: I_IUGOV12 hasta 2021 e I_IUGOV1 desde 2022 (cambio de pregunta en 2022).
with r as (
    select *,
        row_number() over (
            partition by indicador, grupo, geo, anio
            order by case when dataset in ('isoc_ec_ib20') or indic_is = 'I_IUGOV1' then 0 else 1 end
        ) as n
    from {{ source('raw_digital', 'digital_eurostat_personas') }}
    where valor is not null
)

select
    p.cod_pais,
    p.pais,
    cast(r.anio as integer) as anio,
    r.indicador,
    case r.indicador
        when 'uso_12m' then 'Usó internet en los últimos 12 meses'
        when 'uso_diario' then 'Usa internet a diario'
        when 'nunca' then 'Nunca ha usado internet'
        when 'compras_12m' then 'Compró por internet en los últimos 12 meses'
        when 'competencias_basicas' then 'Competencias digitales básicas o superiores'
        when 'administracion' then 'Se relacionó con la administración por internet (12 meses)'
        when 'hogares_internet' then 'Hogares con acceso a internet'
    end as indicador_nombre,
    r.grupo,
    case r.grupo
        when 'IND_TOTAL' then 'Total'
        when 'Y16_24' then '16 a 24 años'
        when 'Y25_54' then '25 a 54 años'
        when 'Y55_74' then '55 a 74 años'
        when 'Y65_74' then '65 a 74 años'
        when 'Y75_MAX' then '75 años o más'
        when 'Y75_89' then '75 a 89 años'
        when 'HHI_Q1' then 'Renta: primer cuartil'
        when 'HHI_Q2' then 'Renta: segundo cuartil'
        when 'HHI_Q3' then 'Renta: tercer cuartil'
        when 'HHI_Q4' then 'Renta: cuarto cuartil'
        when 'I0_2' then 'Estudios bajos'
        when 'I3_4' then 'Estudios medios'
        when 'I5_8' then 'Estudios superiores'
        when 'IND_DEG1' then 'Ciudades'
        when 'IND_DEG2' then 'Pueblos y periferias'
        when 'IND_DEG3' then 'Zonas rurales'
        when 'M_Y16_74' then 'Hombres'
        when 'F_Y16_74' then 'Mujeres'
    end as grupo_nombre,
    case
        when r.grupo = 'IND_TOTAL' then 'Total'
        when r.grupo in ('Y16_24', 'Y25_54', 'Y55_74', 'Y65_74', 'Y75_MAX', 'Y75_89') then 'Edad'
        when r.grupo in ('HHI_Q1', 'HHI_Q2', 'HHI_Q3', 'HHI_Q4') then 'Renta del hogar'
        when r.grupo in ('I0_2', 'I3_4', 'I5_8') then 'Estudios'
        when r.grupo in ('IND_DEG1', 'IND_DEG2', 'IND_DEG3') then 'Grado de urbanización'
        when r.grupo in ('M_Y16_74', 'F_Y16_74') then 'Sexo'
    end as grupo_tipo,
    round(r.valor, 2) as valor_pct
from r
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
where r.n = 1
