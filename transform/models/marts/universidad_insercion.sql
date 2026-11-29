-- Inserción laboral de los egresados de grado: afiliación a la Seguridad Social 1 y 4 años
-- después de egresar, por cohorte (curso de egreso), campo de estudio CINE-F 2013 (total,
-- 10 ámbitos de 2 cifras y campos de 6 cifras), tipo de universidad y sexo (SIIU,
-- Estadística de afiliación a la Seguridad Social de los egresados universitarios).
-- anio_egreso = año del final del curso de egreso; anio_medicion = anio_egreso + años
-- después (año natural en que se mide). bcm = base media de cotización anual por cuenta
-- ajena; real con el deflactor del anio_medicion.
-- Elaboración propia: rendimiento_eur_real = bcm real * tasa de afiliación / 100 (cotización
-- media esperada por egresado, contando como cero a los no afiliados: no es un salario) y
-- puesto = orden de mayor a menor rendimiento entre los campos (o ámbitos) de la misma
-- cohorte, tipo de universidad, sexo y años después de egresar.
with r as (
    select
        curso,
        cast(anio_egreso as integer) as anio_egreso,
        cast(anios_despues as integer) as anios_despues,
        tipo_universidad,
        campo,
        sexo,
        max(valor) filter (where medida = 'tasa_afiliacion') as tasa_afiliacion_pct,
        max(valor) filter (where medida = 'bcm_anual') as bcm_eur,
        max(valor) filter (where medida = 'indefinidos') as indefinidos_pct,
        max(valor) filter (where medida = 'tiempo_completo') as tiempo_completo_pct,
        max(valor) filter (where medida = 'grupo_titulados') as grupo_titulados_pct
    from {{ source('raw_universidad', 'universidad_siiu_insercion') }}
    group by all
),

ambitos as (
    select distinct left(campo, 2) as cod_ambito, regexp_replace(trim(substr(campo, 6)), '\s+', ' ', 'g') as ambito
    from {{ source('raw_universidad', 'universidad_siiu_insercion') }}
    where regexp_matches(campo, '^\d\d - ')
),

c as (
    select
        r.*,
        case when r.campo = 'Todos los campos' then 'total'
             when regexp_matches(r.campo, '^\d\d - ') then 'ambito'
             else 'campo' end as nivel_campo,
        case when r.campo = 'Todos los campos' then '00'
             when regexp_matches(r.campo, '^\d\d - ') then left(r.campo, 2)
             else left(r.campo, 6) end as cod_campo,
        case when r.campo = 'Todos los campos' then 'Todos los campos'
             when regexp_matches(r.campo, '^\d\d - ') then regexp_replace(trim(substr(r.campo, 6)), '\s+', ' ', 'g')
             else trim(substr(r.campo, 10)) end as campo_nombre,
        case when r.campo = 'Todos los campos' then null else left(r.campo, 2) end as cod_ambito,
        cast(r.anio_egreso + r.anios_despues as integer) as anio_medicion,
        (r.bcm_eur is not null and r.tasa_afiliacion_pct is not null) as tiene_rendimiento
    from r
)

select
    c.curso,
    c.anio_egreso,
    c.anios_despues,
    c.anio_medicion,
    c.tipo_universidad,
    c.sexo,
    c.nivel_campo,
    c.cod_campo,
    c.campo_nombre as campo,
    c.cod_ambito,
    a.ambito,
    coalesce(c.cod_ambito in ('05', '06', '07'), false) as es_stem,
    c.tasa_afiliacion_pct,
    c.bcm_eur,
    round(c.bcm_eur * d.factor, 0) as bcm_eur_real,
    c.indefinidos_pct,
    c.tiempo_completo_pct,
    c.grupo_titulados_pct,
    round(c.bcm_eur * d.factor * c.tasa_afiliacion_pct / 100, 0) as rendimiento_eur_real,
    case when c.tiene_rendimiento and c.nivel_campo <> 'total'
         then cast(rank() over (
             partition by c.anio_egreso, c.anios_despues, c.tipo_universidad, c.sexo, c.nivel_campo, c.tiene_rendimiento
             order by c.bcm_eur * c.tasa_afiliacion_pct desc) as integer) end as puesto,
    d.anio_base
from c
left join ambitos a on a.cod_ambito = c.cod_ambito
left join {{ ref('deflactor') }} d on d.anio = c.anio_medicion
