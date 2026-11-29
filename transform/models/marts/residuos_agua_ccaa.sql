-- Agua de abastecimiento urbano por comunidad autónoma y año (INE, Estadística sobre el
-- Suministro y Saneamiento del Agua; anual hasta 2020 y bienal después): litros por
-- habitante y día suministrados a la red, registrados y consumidos por los hogares;
-- pérdidas reales (fugas) y aparentes (errores de medida, fraudes), % de pérdidas, coste
-- unitario en €/m³ corrientes y en euros constantes (ref deflactor), volúmenes y origen
-- del agua. Ceuta y Melilla, que el INE da juntas, no se incluyen.
-- Elaboración propia: hogares_equivalentes_perdidas = pérdidas reales del año / consumo
-- anual de un hogar medio de la comunidad (litros por habitante y día de los hogares x 365 x
-- tamaño medio del hogar de la ECP a 1 de enero de ese año; solo desde 2021).
with crudo as (
    select c.cod_ccaa as cod, a.anio, a.tabla, a.indicador, a.valor
    from {{ source('raw_residuos', 'residuos_ine_agua') }} a
    join {{ ref('stg_residuos_ccaa_codigos') }} c on c.nombre_ine = lower(replace(a.ccaa_ine, ' - ', '-'))
),

ancho as (
    select
        cod, anio,
        max(valor) filter (where tabla = '53454' and indicador like '1. %') as potabilizada_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2. %') as suministrada_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2.1. %') as registrada_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2.1.1. %') as hogares_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2.2. %') as no_registrada_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2.2.1. %') as perdidas_reales_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '2.2.2. %') as perdidas_aparentes_l_hab_dia,
        max(valor) filter (where tabla = '53454' and indicador like '3. %') as perdidas_reales_pct,
        max(valor) filter (where tabla = '53456' and indicador like '1. %') as coste_eur_m3,
        max(valor) filter (where tabla = '53456' and indicador like '1.1 %') as coste_suministro_eur_m3,
        max(valor) filter (where tabla = '53456' and indicador like '1.2 %') as coste_saneamiento_eur_m3,
        max(valor) filter (where tabla = '53447' and indicador like 'Volumen de agua suministrada%') as suministrada_miles_m3,
        max(valor) filter (where tabla = '53447' and indicador like '2. %') as no_registrada_miles_m3,
        max(valor) filter (where tabla = '53447' and indicador like '- P%rdidas reales') as perdidas_reales_miles_m3,
        max(valor) filter (where tabla = '53448' and indicador = '- Hogares') as hogares_miles_m3,
        max(valor) filter (where tabla = '53445' and indicador = 'Total') as captada_miles_m3,
        max(valor) filter (where tabla = '53445' and indicador like 'Desalaci%') as desalada_miles_m3,
        max(valor) filter (where tabla = '53445' and indicador like 'Aguas subterr%') as subterranea_miles_m3
    from crudo
    group by cod, anio
)

select
    case when a.cod = '00' then 'pais' else 'ccaa' end as nivel,
    a.cod,
    t.nombre,
    a.anio,
    a.hogares_l_hab_dia,
    a.suministrada_l_hab_dia,
    a.registrada_l_hab_dia,
    a.no_registrada_l_hab_dia,
    a.perdidas_reales_l_hab_dia,
    a.perdidas_aparentes_l_hab_dia,
    a.perdidas_reales_pct,
    round(100.0 * a.no_registrada_miles_m3 / nullif(a.suministrada_miles_m3, 0), 1) as no_registrada_pct,
    a.coste_eur_m3,
    a.coste_suministro_eur_m3,
    a.coste_saneamiento_eur_m3,
    round(a.coste_eur_m3 * d.factor, 2) as coste_eur_m3_real,
    round(a.coste_suministro_eur_m3 * d.factor, 2) as coste_suministro_eur_m3_real,
    round(a.coste_saneamiento_eur_m3 * d.factor, 2) as coste_saneamiento_eur_m3_real,
    d.anio_base,
    a.suministrada_miles_m3,
    a.hogares_miles_m3,
    a.perdidas_reales_miles_m3,
    a.captada_miles_m3,
    round(100.0 * a.desalada_miles_m3 / nullif(a.captada_miles_m3, 0), 1) as desalada_pct,
    round(100.0 * a.subterranea_miles_m3 / nullif(a.captada_miles_m3, 0), 1) as subterranea_pct,
    h.tamano_medio as tamano_medio_hogar,
    round(a.perdidas_reales_miles_m3 * 1e6 / nullif(a.hogares_l_hab_dia * 365 * h.tamano_medio, 0), -2) as hogares_equivalentes_perdidas
from ancho a
join {{ ref('territorios') }} t on t.cod = a.cod and t.nivel = case when a.cod = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = a.anio
left join {{ ref('demografia_hogares') }} h
    on h.cod = a.cod and h.anio = a.anio and h.nivel = case when a.cod = '00' then 'pais' else 'ccaa' end
where a.hogares_l_hab_dia is not null or a.suministrada_l_hab_dia is not null
