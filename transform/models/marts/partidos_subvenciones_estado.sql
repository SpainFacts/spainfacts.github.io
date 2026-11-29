-- Subvención estatal anual a cada partido con representación en el Congreso
-- (funcionamiento ordinario + seguridad), por año en que se abona, según las
-- resoluciones trimestrales del Ministerio del Interior en el BOE.
-- Euros constantes del último año completo con ref('deflactor').
-- `trimestres_con_dato` cuenta los trimestres del año cubiertos por alguna
-- resolución de funcionamiento (2004-2006 tienen huecos: el BOE no las publicó).
with b as (
    select * from {{ ref('stg_partidos_boe') }}
    where partido is not null
),

cobertura as (
    -- trimestres del año con resolución de funcionamiento publicada
    select anio, count(distinct t) as trimestres_con_dato
    from (
        select anio, unnest(string_split(coalesce(trimestres, '1,2,3,4'), ',')) as t
        from {{ ref('stg_partidos_boe') }}
        where tipo = 'funcionamiento'
    )
    group by anio
),

agregado as (
    select
        anio,
        partido,
        familia,
        sum(importe_eur) filter (where tipo = 'funcionamiento') as subv_funcionamiento_eur,
        sum(importe_eur) filter (where tipo = 'seguridad') as subv_seguridad_eur,
        sum(importe_eur) as subv_total_eur
    from b
    group by anio, partido, familia
),

ultimo as (
    select max(anio) as ultimo_anio from {{ ref('stg_partidos_boe') }}
)

select
    a.anio,
    a.partido,
    a.familia,
    bl.bloque,
    bl.color,
    coalesce(a.subv_funcionamiento_eur, 0) as subv_funcionamiento_eur,
    coalesce(a.subv_seguridad_eur, 0) as subv_seguridad_eur,
    a.subv_total_eur,
    a.subv_total_eur * d.factor as subv_total_eur_real,
    d.anio_base,
    c.trimestres_con_dato,
    -- año completo: los cuatro trimestres publicados y no es el año en curso
    (c.trimestres_con_dato = 4 and a.anio < u.ultimo_anio) as es_completo
from agregado a
join cobertura c using (anio)
cross join ultimo u
left join {{ ref('deflactor') }} d on d.anio = a.anio
left join {{ ref('elecciones_bloques') }} bl on bl.familia = a.familia
where a.anio >= 1996  -- primer año con deflactor
