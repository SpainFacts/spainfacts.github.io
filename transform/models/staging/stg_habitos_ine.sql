-- Encuestas de salud del INE (2006-2023) normalizadas: sexo, edad, grupo de estudios,
-- comunidad (código INE) y categoría (fumador diario, obesidad, sobrepeso, no consta, total).
-- Valores en miles de personas.
with base as (
    select
        edicion,
        encuesta,
        indicador,
        corte,
        case lower(sexo) when 'ambos sexos' then 'Ambos sexos' when 'hombres' then 'Hombres'
            when 'varones' then 'Hombres' when 'mujeres' then 'Mujeres' end as sexo,
        case
            when lower(coalesce(edad, '')) in ('', 'total') then 'Total'
            else regexp_replace(regexp_replace(edad, '^De ', ''), ' años$', '')
        end as edad,
        estudios,
        territorio,
        lower(categoria) as cat,
        valor
    from {{ source('raw_habitos', 'habitos_ine_encuestas') }}
    where valor is not null
)

select
    b.edicion,
    b.encuesta,
    b.indicador,
    b.corte,
    b.sexo,
    b.edad,
    case
        when b.corte <> 'estudios' then 'Total'
        when lower(b.estudios) = 'total' then 'Total'
        when b.estudios in ('Básico e inferior', 'No sabe leer o escribir o estudios primarios incompletos',
                            'Estudios primarios completos', 'Estudios secundarios de 1ª etapa') then 'Básico e inferior'
        when b.estudios in ('Intermedio', 'Estudios secundarios de 2ª etapa') then 'Intermedio'
        when b.estudios in ('Superior', 'Enseñanzas profesionales de grado superior o equivalentes', 'Universitarios') then 'Superior'
        else 'No consta'
    end as nivel_estudios,
    n.cod_ccaa,
    case
        when b.cat in ('total') then 'total'
        when b.cat like 'no consta%' or b.cat like 'no sabe%' then 'no_consta'
        when b.cat like 'fumador%diari%' then 'fumador_diario'
        when b.cat like 'obesidad%' then 'obesidad'
        when b.cat like 'sobrepeso%' then 'sobrepeso'
        else 'otra'
    end as categoria,
    b.valor as miles
from base b
left join {{ ref('habitos_ccaa_nombres') }} n
  on n.nombre_fuente = case when b.corte = 'ccaa' then b.territorio else 'Total Nacional' end
