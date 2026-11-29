-- Composición de cada grupo parlamentario por legislatura (I-XV): diputados, mujeres, edad y
-- diputados nuevos. Cuenta los diputados iniciales (los elegidos que tomaron posesión al
-- constituirse la cámara) en el grupo al que pertenecían al final de su mandato (la fuente
-- solo da el último grupo de cada diputado: quien se pasó al Mixto cuenta en el Mixto).
-- sustitutos: diputados que entraron después para cubrir una vacante.
-- edad_media: edad al tomar posesión (solo X-XV; NULL si falta en más del 20 % del grupo).
select
    d.legislatura,
    d.legislatura_romano,
    d.grupo,
    coalesce(s.grupo_corto, trim(replace(replace(d.grupo, 'Grupo Parlamentario ', ''), ' en el Congreso', ''))) as grupo_corto,
    s.grupo_siglas,
    s.siglas_familia,
    b.bloque,
    coalesce(b.color, s.color, '#9ca3af') as color,
    count(*) filter (where d.inicial) as diputados,
    count(*) filter (where not d.inicial) as sustitutos,
    100.0 * count(*) filter (where d.inicial and d.sexo = 'Mujer') / nullif(count(*) filter (where d.inicial), 0) as mujeres_pct,
    100.0 * count(*) filter (where d.inicial and d.nuevo) / nullif(count(*) filter (where d.inicial and d.nuevo is not null), 0) as nuevos_pct,
    case when count(d.edad) filter (where d.inicial) >= 0.8 * count(*) filter (where d.inicial)
        then avg(d.edad) filter (where d.inicial) end as edad_media
from {{ ref('stg_congreso_diputados') }} d
left join {{ ref('congreso_grupos') }} s on s.legislatura = d.legislatura and s.grupo = d.grupo
left join {{ ref('elecciones_bloques') }} b on b.siglas_familia = s.siglas_familia
where d.grupo is not null and d.grupo <> ''
group by all
having count(*) filter (where d.inicial) > 0
order by d.legislatura, diputados desc
