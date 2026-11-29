-- Total de la subvención estatal anual a los partidos (funcionamiento y
-- seguridad) por año de abono, en euros corrientes, constantes y por habitante.
-- Fuente: resoluciones del Ministerio del Interior en el BOE. Incluye las
-- formaciones que no se asignan a ningún partido (no hay ninguna desde 1995).
with b as (
    select * from {{ ref('stg_partidos_boe') }}
),

cobertura as (
    select anio, count(distinct t) as trimestres_con_dato
    from (
        select anio, unnest(string_split(coalesce(trimestres, '1,2,3,4'), ',')) as t
        from b
        where tipo = 'funcionamiento'
    )
    group by anio
),

agregado as (
    select
        anio,
        sum(importe_eur) filter (where tipo = 'funcionamiento') as subv_funcionamiento_eur,
        coalesce(sum(importe_eur) filter (where tipo = 'seguridad'), 0) as subv_seguridad_eur,
        sum(importe_eur) as subv_total_eur,
        count(distinct partido) as partidos
    from b
    group by anio
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
),

ultimo as (select max(anio) as ultimo_anio from b)

select
    a.anio,
    a.subv_funcionamiento_eur,
    a.subv_seguridad_eur,
    a.subv_total_eur,
    a.subv_total_eur * d.factor as subv_total_eur_real,
    a.subv_total_eur * d.factor / p.poblacion as subv_eur_hab_real,
    d.anio_base,
    p.poblacion,
    a.partidos,
    c.trimestres_con_dato,
    (c.trimestres_con_dato = 4 and a.anio < u.ultimo_anio) as es_completo,
    (a.anio = u.ultimo_anio) as es_parcial
from agregado a
join cobertura c using (anio)
cross join ultimo u
left join {{ ref('deflactor') }} d on d.anio = a.anio
-- años sin cifra de población (1997 y el año en curso): la del último año anterior
asof left join poblacion p on p.anio <= a.anio
where a.anio >= 1996  -- primer año con deflactor
