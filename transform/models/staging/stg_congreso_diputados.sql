-- Diputados por legislatura (I-XV) con sexo, edad al tomar posesión (X-XV) y si repiten.
-- nuevo: no aparece (mismo «Apellidos, Nombre» normalizado) en ninguna legislatura anterior
--   desde la I. En la I no se calcula (la Constituyente no está en la carga). El nombre puede
--   cambiar de grafía entre legislaturas (tildes, segundo apellido), lo que sobrestima algo los nuevos.
-- inicial: elegido en las elecciones y con alta hasta 7 días después de la constitución (son 350,
--   348 en la VI); los demás son sustitutos que cubrieron vacantes.
with d as (
    select
        r.legislatura,
        r.cod_parlamentario,
        r.apellidos_nombre,
        trim(regexp_replace(lower(strip_accents(r.apellidos_nombre)), '[^a-z]+', ' ', 'g')) as clave_nombre,
        case r.genero when 2 then 'Mujer' when 1 then 'Hombre' end as sexo,
        r.grupo,
        r.formacion,
        r.circunscripcion,
        r.fecha_alta,
        r.fecha_baja
    from {{ source('raw_congreso', 'congreso_diputados') }} r
    qualify row_number() over (partition by r.legislatura, r.cod_parlamentario order by r.fecha_alta) = 1
)
select
    d.legislatura,
    l.legislatura_romano,
    d.cod_parlamentario,
    d.sexo,
    d.grupo,
    d.formacion,
    d.circunscripcion,
    d.fecha_alta,
    d.fecha_baja,
    d.fecha_alta <= l.inicio + interval 7 day as inicial,
    case when d.legislatura = 1 then null
        else not exists (select 1 from d d2 where d2.clave_nombre = d.clave_nombre and d2.legislatura < d.legislatura)
    end as nuevo,
    case when n.fecha_nacimiento is not null
        then date_diff('year', n.fecha_nacimiento, d.fecha_alta)
            - case when strftime(d.fecha_alta, '%m%d') < strftime(n.fecha_nacimiento, '%m%d') then 1 else 0 end
    end as edad
from d
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = d.legislatura
left join {{ source('raw_congreso', 'congreso_nacimientos') }} n
    on n.legislatura = d.legislatura and n.cod_parlamentario = d.cod_parlamentario
