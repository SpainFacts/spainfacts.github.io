-- Elaboración propia: subvención estatal anual (funcionamiento + seguridad) por
-- voto y por escaño obtenidos en las elecciones al Congreso, por legislatura y
-- familia política.
-- Cada resolución del BOE se asigna a la legislatura vigente a mitad del
-- (primer) trimestre que paga (las subvenciones se reparten según las últimas elecciones
-- al Congreso: art. 3 de la LO 8/2007). Por legislatura se suma lo abonado en
-- euros constantes y se divide por los años cubiertos (trimestres / 4) para
-- dar una subvención media anual; esa media se divide por los votos y escaños
-- de la familia en esas elecciones (ref elecciones_partidos, tipo 02).
-- Solo legislaturas con al menos 4 trimestres pagados y desde 1996 (antes no
-- hay texto en el BOE). Los trimestres de 2004-2006 sin resolución publicada
-- no se cuentan (la media usa solo los trimestres con dato).
with elecciones as (
    select distinct fecha
    from {{ ref('elecciones_partidos') }}
    where tipo = '02'
),

legis as (
    select fecha as fecha_eleccion, lead(fecha) over (order by fecha) as fecha_siguiente
    from elecciones
),

pagos as (
    select
        b.fecha,
        b.anio,
        b.trimestres,
        b.boe_id,
        b.tipo,
        b.familia,
        b.importe_eur * d.factor as importe_eur_real,
        d.anio_base
    from {{ ref('stg_partidos_boe') }} b
    join {{ ref('deflactor') }} d on d.anio = b.anio
    where b.familia is not null
),

pagos_legis as (
    select p.*, l.fecha_eleccion
    from pagos p
    join legis l
        -- mitad del (primer) trimestre pagado
        on p.fecha + interval 45 day >= l.fecha_eleccion
        and (l.fecha_siguiente is null or p.fecha + interval 45 day < l.fecha_siguiente)
),

trimestres as (
    -- trimestres distintos pagados por legislatura (resoluciones de funcionamiento)
    select fecha_eleccion, count(distinct anio_trimestre) as trimestres
    from (
        select fecha_eleccion,
            anio || '-' || unnest(string_split(coalesce(trimestres, '1,2,3,4'), ',')) as anio_trimestre
        from (select distinct fecha_eleccion, anio, trimestres from pagos_legis where tipo = 'funcionamiento')
    )
    group by fecha_eleccion
),

subv as (
    select fecha_eleccion, familia, sum(importe_eur_real) as subv_eur_real, max(anio_base) as anio_base
    from pagos_legis
    group by fecha_eleccion, familia
),

votos as (
    select fecha as fecha_eleccion, familia, sum(votos) as votos, sum(escanos) as escanos
    from {{ ref('elecciones_partidos') }}
    where tipo = '02'
    group by fecha, familia
)

select
    s.fecha_eleccion,
    cast(year(s.fecha_eleccion) as integer) as anio_eleccion,
    s.familia,
    bl.bloque,
    bl.color,
    t.trimestres,
    s.subv_eur_real,
    s.subv_eur_real / (t.trimestres / 4.0) as subv_anual_eur_real,
    v.votos,
    v.escanos,
    s.subv_eur_real / (t.trimestres / 4.0) / nullif(v.votos, 0) as eur_real_por_voto_anio,
    s.subv_eur_real / (t.trimestres / 4.0) / nullif(v.escanos, 0) as eur_real_por_escano_anio,
    s.anio_base
from subv s
join trimestres t using (fecha_eleccion)
left join votos v using (fecha_eleccion, familia)
left join {{ ref('elecciones_bloques') }} bl on bl.familia = s.familia
where t.trimestres >= 4
  and s.fecha_eleccion >= date '1993-01-01'
