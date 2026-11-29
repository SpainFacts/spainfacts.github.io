-- Salario reglamentario anual del profesorado de centros públicos (cualificación más
-- habitual) al empezar, con 15 años de experiencia y en lo más alto de la escala, en dólares
-- convertidos en paridad de poder de compra (precios constantes de la OCDE), y horas lectivas
-- reglamentarias al año, por etapa. España, media OCDE y países de referencia.
-- Fuente: OCDE, Education at a Glance (SDMX: DSD_EAG_SAL_STA@DF_TCH y DSD_EAG_WT@DF_STA_TCH).
with o as (
    select * from {{ source('raw_escuela', 'escuela_ocde') }}
    where medida in ('salario', 'horas_lectivas') and coalesce(institucion, 'INST_EDU_PUB') = 'INST_EDU_PUB'
),

agregado as (
    select
        ref_area,
        cast(anio as integer) as anio,
        nivel_educativo,
        max(valor) filter (where medida = 'salario' and unidad = 'USD_PPP' and cualificacion = 'TYP' and experiencia = 'EXP0') as salario_inicial_usd_ppa,
        max(valor) filter (where medida = 'salario' and unidad = 'USD_PPP' and cualificacion = 'TYP' and experiencia = 'EXP15') as salario_15_anios_usd_ppa,
        max(valor) filter (where medida = 'salario' and unidad = 'USD_PPP' and cualificacion = 'TYP' and experiencia = 'EXPMAX') as salario_maximo_usd_ppa,
        max(valor) filter (where medida = 'horas_lectivas' and measure = 'WKT_STA_TCH' and unidad = 'H_Y') as horas_lectivas_anio
    from o
    group by 1, 2, 3
)

select
    a.anio,
    p.cod_pais,
    p.pais,
    a.nivel_educativo as isced11,
    case a.nivel_educativo
        when 'ISCED11_02' then 'Infantil (3-5 años)'
        when 'ISCED11_1' then 'Primaria'
        when 'ISCED11_24' then 'Secundaria inferior (ESO)'
        when 'ISCED11_34' then 'Bachillerato'
    end as nivel_educativo,
    a.salario_inicial_usd_ppa,
    a.salario_15_anios_usd_ppa,
    a.salario_maximo_usd_ppa,
    a.horas_lectivas_anio
from agregado a
join {{ ref('paises_iso') }} p on (p.iso3 = a.ref_area or p.cod_pais = a.ref_area)
where a.nivel_educativo in ('ISCED11_02', 'ISCED11_1', 'ISCED11_24', 'ISCED11_34')
  and (a.salario_15_anios_usd_ppa is not null or a.horas_lectivas_anio is not null)
