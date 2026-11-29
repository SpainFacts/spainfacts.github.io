-- Elaboración propia: dónde «muerde» más el salario mínimo. SMI anual de cada año frente a la
-- ganancia bruta anual por trabajador de cada comunidad (España = '00') según la Encuesta Anual
-- de Estructura Salarial (INE, tabla 28191), desde 2008. Método en
-- docs/elaboracion-propia/afiliacion.md.
--   smi_anual: 14 pagas del SMI medio del año (afiliacion_smi).
--   ganancia_media / ganancia_mediana / ganancia_p10: ganancia bruta anual por trabajador de
--     ambos sexos, en euros de cada año (incluye a los trabajadores a tiempo parcial y a los que
--     no trabajaron el año entero: por eso el percentil 10 puede quedar por debajo del SMI).
--   smi_sobre_mediana_pct: SMI anual / ganancia mediana x 100 (un índice de Kaitz regional);
--     smi_sobre_media_pct: SMI anual / ganancia media x 100.
--   ganancia_mediana_real: mediana en euros constantes del último año completo (anio_base).
-- No se corrige por diferencias de precios entre comunidades. Ceuta y Melilla no se publican.
with ees as (
    select
        cast(s.anyo as integer) as anio,
        n.cod_ccaa,
        max(s.valor) filter (where s.serie ilike '%. Media.%' or s.serie ilike '%. Media. ') as ganancia_media,
        max(s.valor) filter (where s.serie ilike '%. Mediana.%') as ganancia_mediana,
        max(s.valor) filter (where s.serie ilike '%. Percentil 10.%') as ganancia_p10
    from {{ source('raw_afiliacion', 'afiliacion_ine_ees_ccaa') }} s
    join {{ ref('ine_ccaa_nombres') }} n on n.nombre_ine = split_part(s.serie, '. ', 2)
    where s.serie like 'Ambos sexos. %' and split_part(s.serie, '. ', 3) = 'Dato base' and s.valor is not null
    group by 1, 2
)

select
    t.nivel,
    e.cod_ccaa as cod,
    t.nombre,
    e.anio,
    s.smi_anual,
    e.ganancia_media,
    e.ganancia_mediana,
    e.ganancia_p10,
    100.0 * s.smi_anual / e.ganancia_mediana as smi_sobre_mediana_pct,
    100.0 * s.smi_anual / e.ganancia_media as smi_sobre_media_pct,
    e.ganancia_mediana * d.factor as ganancia_mediana_real,
    d.anio_base
from ees e
join {{ ref('afiliacion_smi') }} s on s.anio = e.anio
join {{ ref('territorios') }} t on t.cod = e.cod_ccaa and t.nivel = case when e.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = e.anio
order by e.cod_ccaa, e.anio
