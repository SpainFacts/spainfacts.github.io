-- ELABORACIÓN PROPIA (método en docs/elaboracion-propia/financiacion.md).
-- Cómo cambia la financiación por habitante ajustado de cada comunidad, y su
-- puesto, a medida que se suman las piezas del sistema de financiación:
--   1 Capacidad tributaria          tributos cedidos en términos normativos
--   2 + Fondo de Garantía           la nivelación (75 % de los tributos de todas
--                                   se reparte por población ajustada)
--   3 + Fondo de Suficiencia        cierra la diferencia con el statu quo de 2009;
--                                   aquí se restan también las competencias no
--                                   homogéneas, que son lo que ese fondo paga de
--                                   más a algunas comunidades = financiación
--                                   homogénea antes de convergencia (cuadro 2.2.3)
--   4 + Fondos de convergencia      Competitividad y Cooperación = financiación
--                                   homogénea definitiva
-- Euros reales por habitante ajustado; índice: media de las 15 = 100; puesto 1
-- = la mejor financiada en esa etapa.
with escalones as (
    select
        anio, cod_ccaa, ccaa, poblacion_ajustada, anio_base,
        capacidad_tributaria_eur_hab_aj_real as e1,
        capacidad_tributaria_eur_hab_aj_real + fondo_garantia_eur_hab_aj_real as e2,
        capacidad_tributaria_eur_hab_aj_real + fondo_garantia_eur_hab_aj_real
            + fondo_suficiencia_eur_hab_aj_real - competencias_no_homogeneas_eur_hab_aj_real as e3,
        financiacion_homogenea_eur_hab_aj_real as e4
    from {{ ref('financiacion_ccaa') }}
),

largo as (
    select anio, cod_ccaa, ccaa, poblacion_ajustada, anio_base, 1 as etapa_orden,
        'Capacidad tributaria' as etapa, e1 as eur_hab_aj_real from escalones
    union all
    select anio, cod_ccaa, ccaa, poblacion_ajustada, anio_base, 2,
        '+ Fondo de Garantía', e2 from escalones
    union all
    select anio, cod_ccaa, ccaa, poblacion_ajustada, anio_base, 3,
        '+ Fondo de Suficiencia', e3 from escalones
    union all
    select anio, cod_ccaa, ccaa, poblacion_ajustada, anio_base, 4,
        '+ Fondos de convergencia', e4 from escalones
),

con_media as (
    select
        *,
        sum(eur_hab_aj_real * poblacion_ajustada) over (partition by anio, etapa_orden)
            / sum(poblacion_ajustada) over (partition by anio, etapa_orden) as media
    from largo
)

select
    anio,
    cod_ccaa,
    ccaa,
    etapa_orden,
    etapa,
    eur_hab_aj_real,
    round(100 * eur_hab_aj_real / media, 2) as indice,
    cast(rank() over (partition by anio, etapa_orden order by eur_hab_aj_real desc) as integer) as puesto,
    anio_base,
    cod_ccaa || '-' || anio || '-' || etapa_orden as clave
from con_media
