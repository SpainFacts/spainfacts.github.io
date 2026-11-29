-- Régimen de tenencia de la vivienda de los hogares por comunidad autónoma, anual
-- desde 2004 (INE, Encuesta de Condiciones de Vida, tabla 76845), % de hogares.
-- España como fila (nivel 'pais'). «Propiedad» es la suma de sus dos subcategorías
-- (es_subtotal = true). En Ceuta, Melilla y las comunidades pequeñas la muestra es
-- reducida: las cifras de un año pueden oscilar mucho.
select
    e.anio,
    case when e.territorio = 'Total Nacional' then 'pais' else 'ccaa' end as nivel,
    n.cod_ccaa as cod,
    t.nombre,
    t.ruta,
    e.regimen,
    case e.regimen
        when 'Propiedad' then 0 when 'Propiedad sin hipoteca' then 1 when 'Propiedad con hipoteca' then 2
        when 'Alquiler a precio de mercado' then 3 when 'Alquiler inferior al precio de mercado' then 4
        else 5 end as orden,
    e.regimen = 'Propiedad' as es_subtotal,
    e.hogares_pct,
    n.cod_ccaa || '-' || e.anio || '-' || e.regimen as clave
from {{ ref('stg_parquevivienda_ecv') }} e
join {{ ref('ine_ccaa_nombres') }} n on n.nombre_ine = e.territorio
join {{ ref('territorios') }} t
    on t.nivel = case when e.territorio = 'Total Nacional' then 'pais' else 'ccaa' end and t.cod = n.cod_ccaa
where e.tabla = '76845'
