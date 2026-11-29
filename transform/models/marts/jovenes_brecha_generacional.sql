-- Índice de brecha generacional (elaboración propia, método en
-- docs/elaboracion-propia/jovenes.md). Por país y año, cada componente compara a los
-- mayores de 65 años con los jóvenes y se expresa como «ventaja de los mayores»: un
-- cociente en el que 1 significa igualdad y más de 1, que los mayores están mejor.
--   renta_mediana      renta mediana equivalente 65+ / 18-24 años (ilc_di03)
--   riesgo_pobreza     tasa de pobreza 16-29 / 65+ (ilc_li02; invertido: más pobreza
--                      joven = más ventaja de los mayores)
--   sobrecarga_vivienda sobrecarga del coste de la vivienda 15-29 / 65+ (ilc_lvho07a)
--   gasto_publico      gasto en vejez por persona de 65+ / gasto en educación, familia y
--                      vivienda por menor de 30 (gov_10a_exp y demo_pjangroup)
--   propiedad_vivienda solo España: % de hogares propietarios con persona de referencia
--                      de 65+ / de 16-29 (INE, ECV tabla 9994); no entra en el índice
--   indice             media geométrica de los cuatro primeros, solo si están los cuatro
-- Los grupos de edad de los jóvenes no son idénticos en cada componente porque Eurostat
-- no publica un mismo corte en todas las tablas (ver el método).
with renta as (
    select
        cod_pais, pais, anio,
        'renta_mediana' as componente,
        '18 a 24 años' as grupo_jovenes,
        max(case when cod_edad = 'Y18-24' then renta_mediana_eur end) as valor_jovenes,
        max(case when cod_edad = 'Y_GE65' then renta_mediana_eur end) as valor_mayores
    from {{ ref('jovenes_renta_ue') }}
    group by cod_pais, pais, anio
),

pobreza as (
    select
        cod_pais, pais, anio,
        'riesgo_pobreza' as componente,
        '16 a 29 años' as grupo_jovenes,
        max(case when cod_edad = 'Y16-29' then valor_pct end) as valor_jovenes,
        max(case when cod_edad = 'Y_GE65' then valor_pct end) as valor_mayores
    from {{ ref('jovenes_indicadores_ue') }}
    where indicador = 'riesgo_pobreza'
    group by cod_pais, pais, anio
),

sobrecarga as (
    select
        cod_pais, pais, anio,
        'sobrecarga_vivienda' as componente,
        '15 a 29 años' as grupo_jovenes,
        max(case when cod_edad = 'Y15-29' then valor_pct end) as valor_jovenes,
        max(case when cod_edad = 'Y_GE65' then valor_pct end) as valor_mayores
    from {{ ref('jovenes_indicadores_ue') }}
    where indicador = 'sobrecarga_vivienda'
    group by cod_pais, pais, anio
),

gasto as (
    select
        cod_pais, pais, anio,
        'gasto_publico' as componente,
        'menores de 30' as grupo_jovenes,
        gasto_jovenes_eur_hab_real as valor_jovenes,
        gasto_mayores_eur_hab_real as valor_mayores
    from {{ ref('jovenes_gasto_edad_ue') }}
),

propiedad as (
    select
        'ES' as cod_pais, 'España' as pais, anio,
        'propiedad_vivienda' as componente,
        '16 a 29 años' as grupo_jovenes,
        max(case when grupo_edad = 'De 16 a 29 años' then hogares_pct end) as valor_jovenes,
        max(case when grupo_edad = '65 y más años' then hogares_pct end) as valor_mayores
    from {{ ref('jovenes_tenencia_edad') }}
    where regimen = 'Propiedad'
    group by anio
),

comp as (
    select *, valor_mayores / nullif(valor_jovenes, 0) as ventaja_mayores from renta
    union all
    select *, valor_jovenes / nullif(valor_mayores, 0) from pobreza
    union all
    select *, valor_jovenes / nullif(valor_mayores, 0) from sobrecarga
    union all
    select *, valor_mayores / nullif(valor_jovenes, 0) from gasto
    union all
    select *, valor_mayores / nullif(valor_jovenes, 0) from propiedad
),

comp_ok as (
    select * from comp
    where valor_jovenes is not null and valor_mayores is not null and ventaja_mayores > 0
),

indice as (
    select
        cod_pais,
        any_value(pais) as pais,
        anio,
        'indice' as componente,
        cast(null as varchar) as grupo_jovenes,
        cast(null as double) as valor_jovenes,
        cast(null as double) as valor_mayores,
        exp(avg(ln(ventaja_mayores))) as ventaja_mayores
    from comp_ok
    where componente in ('renta_mediana', 'riesgo_pobreza', 'sobrecarga_vivienda', 'gasto_publico')
    group by cod_pais, anio
    having count(*) = 4
)

select
    cod_pais,
    pais,
    anio,
    componente,
    case componente
        when 'indice' then 'Índice de brecha generacional'
        when 'renta_mediana' then 'Renta mediana'
        when 'riesgo_pobreza' then 'Riesgo de pobreza'
        when 'sobrecarga_vivienda' then 'Sobrecarga del coste de la vivienda'
        when 'gasto_publico' then 'Gasto público por persona'
        when 'propiedad_vivienda' then 'Hogares propietarios'
    end as componente_nombre,
    grupo_jovenes,
    valor_jovenes,
    valor_mayores,
    ventaja_mayores
from (
    select * from comp_ok
    union all
    select * from indice
)
order by cod_pais, componente, anio
