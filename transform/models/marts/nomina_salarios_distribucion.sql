-- Distribución del salario bruto anual por trabajador (INE, Encuesta Anual de Estructura
-- Salarial, tabla 28191): media y percentiles 10, 25, 50 (mediana), 75 y 90 por sexo, para
-- España y cada comunidad, desde 2008, en euros corrientes y en euros constantes del último
-- año completo (mother.deflactor). Sirve para situar un salario en la distribución.
with r as (
    select
        cast(anyo as integer) as anio,
        split_part(serie, '. ', 1) as sexo,
        split_part(serie, '. ', 2) as territorio_ine,
        trim(split_part(serie, '. ', 4), '. ') as estadistico,
        valor
    from {{ source('raw_nomina', 'nomina_ine_eaes') }}
    where valor is not null and split_part(serie, '. ', 3) = 'Dato base'
),

ancho as (
    select
        anio, sexo, territorio_ine,
        max(valor) filter (where estadistico = 'Media') as media,
        max(valor) filter (where estadistico = 'Percentil 10') as p10,
        max(valor) filter (where estadistico = 'Cuartil inferior') as p25,
        max(valor) filter (where estadistico = 'Mediana') as p50,
        max(valor) filter (where estadistico = 'Cuartil superior') as p75,
        max(valor) filter (where estadistico = 'Percentil 90') as p90
    from r
    group by 1, 2, 3
)

select
    a.anio,
    case when n.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    n.cod_ccaa as cod,
    t.nombre,
    a.sexo,
    a.media as salario_medio_eur,
    a.p10 as percentil_10_eur,
    a.p25 as percentil_25_eur,
    a.p50 as mediana_eur,
    a.p75 as percentil_75_eur,
    a.p90 as percentil_90_eur,
    round(a.media * d.factor, 2) as salario_medio_eur_real,
    round(a.p10 * d.factor, 2) as percentil_10_eur_real,
    round(a.p25 * d.factor, 2) as percentil_25_eur_real,
    round(a.p50 * d.factor, 2) as mediana_eur_real,
    round(a.p75 * d.factor, 2) as percentil_75_eur_real,
    round(a.p90 * d.factor, 2) as percentil_90_eur_real,
    d.anio_base
from ancho a
join {{ ref('ine_ccaa_nombres') }} n on n.nombre_ine = a.territorio_ine
join {{ ref('territorios') }} t
  on t.cod = n.cod_ccaa and t.nivel = case when n.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = a.anio
