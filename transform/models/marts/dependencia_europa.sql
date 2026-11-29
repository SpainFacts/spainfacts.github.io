-- Cuidados de larga duración en Europa por país y año (Eurostat).
--   gasto_cld_sanitario_pib_pct: gasto en cuidados de larga duración, parte sanitaria
--     (SHA, función HC.3), % del PIB. No incluye la parte social (HCR.1), que en España
--     es la mayor parte del gasto en dependencia: sirve para comparar países, no como
--     gasto total en dependencia.
--   gasto_cld_sanitario_pps_hab: lo mismo en estándares de poder de compra por habitante.
--   camas_cld_por_1000_mayores: camas en centros de cuidados de larga duración
--     (hlth_rs_bdltc) por 1.000 personas de 65 y más (demo_pjanbroad).
--   mayores_viven_solos_pct: % de la población de 65 y más que vive sola (ilc_lvps30).
--   cuidadores_informales_pct: % de la población de 15 y más que cuida al menos una vez
--     por semana a alguien por edad, enfermedad o discapacidad (EHIS 2014 y 2019).
-- Países con el seed paises_iso (código Eurostat -> ISO2 y nombre en castellano).
with largo as (
    select indicador, geo, cast(anio as integer) as anio, max(valor) as valor
    from {{ source('raw_dependencia', 'dependencia_eurostat') }}
    where indicador not like 'proy_%'
    group by 1, 2, 3
),

ancho as (
    select
        geo,
        anio,
        max(valor) filter (where indicador = 'gasto_cld_sanitario_pib') as gasto_cld_sanitario_pib_pct,
        max(valor) filter (where indicador = 'gasto_cld_sanitario_pps_hab') as gasto_cld_sanitario_pps_hab,
        max(valor) filter (where indicador = 'camas_cld') as camas_cld,
        max(valor) filter (where indicador = 'poblacion_65') as poblacion_65,
        max(valor) filter (where indicador = 'poblacion_80_pct') as poblacion_80_pct,
        max(valor) filter (where indicador = 'mayores_viven_solos_pct') as mayores_viven_solos_pct,
        max(valor) filter (where indicador = 'cuidadores_informales_pct') as cuidadores_informales_pct,
        max(valor) filter (where indicador = 'cuidadoras_informales_mujeres_pct') as cuidadoras_informales_mujeres_pct
    from largo
    group by 1, 2
)

select
    p.cod_pais,
    p.pais,
    p.es_ue,
    p.cod_pais = 'EU27_2020' as es_media_ue,
    a.anio,
    a.gasto_cld_sanitario_pib_pct,
    a.gasto_cld_sanitario_pps_hab,
    cast(a.camas_cld as bigint) as camas_cld,
    1000.0 * a.camas_cld / nullif(a.poblacion_65, 0) as camas_cld_por_1000_mayores,
    cast(a.poblacion_65 as bigint) as poblacion_65,
    a.poblacion_80_pct,
    a.mayores_viven_solos_pct,
    a.cuidadores_informales_pct,
    a.cuidadoras_informales_mujeres_pct
from ancho a
join {{ ref('paises_iso') }} p on p.eurostat = a.geo
where p.es_europa or p.cod_pais = 'EU27_2020'
order by p.cod_pais, a.anio
