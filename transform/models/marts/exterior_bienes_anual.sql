-- Resumen anual del comercio de bienes de España (Eurostat Comext DS-045409).
-- Totales en millones de euros corrientes y constantes y en euros por habitante
-- constantes (padrón a 1 de enero, INE; deflactor IPC); peso de la UE-27, de China,
-- de Estados Unidos, del Reino Unido y de Marruecos en exportaciones e importaciones;
-- saldo energético (capítulo 27 del Sistema Armonizado: combustibles, petróleo, gas y
-- electricidad) y no energético.
with socios as (
    select
        anio,
        sum(exportaciones_meur) as exportaciones_meur,
        sum(importaciones_meur) as importaciones_meur,
        sum(exportaciones_meur) filter (where es_ue) as exp_ue,
        sum(importaciones_meur) filter (where es_ue) as imp_ue,
        sum(exportaciones_meur) filter (where cod_pais = 'CN') as exp_cn,
        sum(importaciones_meur) filter (where cod_pais = 'CN') as imp_cn,
        sum(exportaciones_meur) filter (where cod_pais = 'US') as exp_us,
        sum(importaciones_meur) filter (where cod_pais = 'US') as imp_us,
        sum(exportaciones_meur) filter (where cod_pais = 'GB') as exp_gb,
        sum(importaciones_meur) filter (where cod_pais = 'GB') as imp_gb,
        sum(exportaciones_meur) filter (where cod_pais = 'MA') as exp_ma,
        sum(importaciones_meur) filter (where cod_pais = 'MA') as imp_ma
    from {{ ref('exterior_socios') }}
    group by 1
),

energia as (
    select
        anio,
        sum(saldo_meur) filter (where es_energia) as saldo_energetico_meur,
        sum(saldo_meur) filter (where not es_energia) as saldo_no_energetico_meur,
        sum(importaciones_meur) filter (where es_energia) as importaciones_energia_meur
    from {{ ref('exterior_capitulos') }}
    group by 1
),

poblacion as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    s.anio,
    s.exportaciones_meur,
    s.importaciones_meur,
    s.exportaciones_meur - s.importaciones_meur as saldo_meur,
    s.exportaciones_meur * d.factor as exportaciones_meur_real,
    s.importaciones_meur * d.factor as importaciones_meur_real,
    (s.exportaciones_meur - s.importaciones_meur) * d.factor as saldo_meur_real,
    s.exportaciones_meur * 1e6 * d.factor / p.poblacion as exportaciones_eur_hab_real,
    s.importaciones_meur * 1e6 * d.factor / p.poblacion as importaciones_eur_hab_real,
    100 * s.exportaciones_meur / s.importaciones_meur as tasa_cobertura_pct,
    100 * s.exp_ue / s.exportaciones_meur as export_ue_pct,
    100 * s.imp_ue / s.importaciones_meur as import_ue_pct,
    100 * s.exp_cn / s.exportaciones_meur as export_china_pct,
    100 * s.imp_cn / s.importaciones_meur as import_china_pct,
    100 * s.exp_us / s.exportaciones_meur as export_eeuu_pct,
    100 * s.imp_us / s.importaciones_meur as import_eeuu_pct,
    100 * s.exp_gb / s.exportaciones_meur as export_reino_unido_pct,
    100 * s.imp_gb / s.importaciones_meur as import_reino_unido_pct,
    100 * s.exp_ma / s.exportaciones_meur as export_marruecos_pct,
    100 * s.imp_ma / s.importaciones_meur as import_marruecos_pct,
    e.saldo_energetico_meur,
    e.saldo_no_energetico_meur,
    e.saldo_energetico_meur * d.factor as saldo_energetico_meur_real,
    e.saldo_no_energetico_meur * d.factor as saldo_no_energetico_meur_real,
    100 * e.importaciones_energia_meur / s.importaciones_meur as import_energia_pct,
    p.poblacion,
    d.anio_base
from socios s
left join energia e using (anio)
left join poblacion p using (anio)
left join {{ ref('deflactor') }} d using (anio)
order by s.anio
