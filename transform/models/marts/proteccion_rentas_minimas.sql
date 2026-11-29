-- Rentas mínimas de inserción de las comunidades autónomas (Ministerio de Derechos
-- Sociales, Informe de Rentas Mínimas de Inserción). Una fila por año y territorio:
-- España desde 2003 (cuadro 9 del último informe) y cada comunidad desde 2024 (cuadro 2.1).
--   titulares                    personas titulares de la prestación atendidas en el año
--   perceptores                  titulares más miembros dependientes de sus hogares
--   gasto_eur / _real            gasto ejecutado en el año; _real en euros constantes del año base
--   gasto_eur_hab_real           gasto por habitante (padrón), euros constantes
--   perceptores_por_1000_hab     perceptores por 1.000 habitantes
--   gasto_por_perceptor_eur_real gasto anual por perceptor, euros constantes
--   cuantia_basica_eur           cuantía mensual para una persona sola (en España, la media
--                                de las comunidades); _real en euros constantes
-- Las personas son las atendidas a lo largo del año (no a una fecha) y cada comunidad cuenta a
-- los miembros dependientes a su manera: algunas no los informan (perceptores = titulares).
with serie as (
    select cast(anio as integer) as anio, 'pais' as nivel, '00' as cod,
        titulares, perceptores, gasto_eur, cuantia_minima_media_eur as cuantia_basica_eur
    from {{ source('raw_proteccion', 'proteccion_rmi_serie') }}
),

ccaa as (
    select cast(anio as integer) as anio, nivel, cod, titulares, perceptores, gasto_eur, cuantia_basica_eur
    from {{ source('raw_proteccion', 'proteccion_rmi_ccaa') }}
    where nivel = 'ccaa'
),

todo as (
    select * from serie
    union all
    select * from ccaa
),

pob as (
    select nivel, cod, anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
)

select
    x.anio,
    x.nivel,
    x.cod,
    t.nombre,
    cast(x.titulares as integer) as titulares,
    cast(x.perceptores as integer) as perceptores,
    x.gasto_eur,
    x.gasto_eur * d.factor as gasto_eur_real,
    x.gasto_eur * d.factor / pb.poblacion as gasto_eur_hab_real,
    1000 * x.perceptores / pb.poblacion as perceptores_por_1000_hab,
    x.gasto_eur * d.factor / nullif(x.perceptores, 0) as gasto_por_perceptor_eur_real,
    x.cuantia_basica_eur,
    x.cuantia_basica_eur * d.factor as cuantia_basica_eur_real,
    d.anio_base,
    pb.poblacion
from todo x
left join {{ ref('territorios') }} t on t.nivel = x.nivel and t.cod = x.cod
left join pob pb on pb.nivel = x.nivel and pb.cod = x.cod
    and pb.anio = (select max(anio) from pob where anio <= x.anio)
left join {{ ref('deflactor') }} d on d.anio = x.anio
order by x.anio, x.nivel, x.cod
