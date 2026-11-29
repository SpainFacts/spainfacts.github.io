-- Balance de los hogares por habitante: qué tienen (vivienda, depósitos, acciones,
-- fondos...) y qué deben (préstamos), por país de la zona euro y trimestre (BCE, DWA,
-- euros por habitante). «Otros activos financieros» es el resto hasta el total de
-- activos (seguros de vida, planes de pensiones y otros que el BCE no desglosa en todos
-- los países). Pasivos en positivo. Euros constantes con el IPCA de cada país.
with hab as (
    select *
    from {{ ref('stg_riqueza_dwa') }}
    where unidad = 'EUR_R_POP' and grupo = '_Z'
),

partidas (lado, instrumento, partida_id, partida, orden) as (
    values
        ('A', 'NUN', 'vivienda', 'Vivienda', 1),
        ('A', 'NUB', 'negocio_no_financiero', 'Activos reales de negocios propios', 2),
        ('A', 'F2M', 'depositos', 'Efectivo y depósitos', 3),
        ('A', 'F3', 'renta_fija', 'Renta fija', 4),
        ('A', 'F511', 'acciones_cotizadas', 'Acciones cotizadas', 5),
        ('A', 'F51M', 'acciones_no_cotizadas', 'Acciones no cotizadas y participaciones', 6),
        ('A', 'F52', 'fondos', 'Fondos de inversión', 7),
        ('A', 'F_NNA', 'activos_totales', 'Activos totales', 10),
        ('L', 'F4B', 'prestamos_vivienda', 'Préstamos para vivienda', 11),
        ('L', 'F4X', 'otros_prestamos', 'Otros préstamos', 12),
        ('L', 'F_NNA', 'pasivos_totales', 'Pasivos totales', 13),
        ('N', 'NWA', 'riqueza_neta', 'Riqueza neta', 20)
),

valores as (
    select
        h.cod_pais, h.pais, h.fecha, h.anio, h.trimestre,
        p.partida_id, p.partida, p.orden,
        case p.lado when 'A' then 'Activo' when 'L' then 'Pasivo' else 'Neto' end as lado,
        abs(h.valor) as eur_hab,
        abs(h.valor) * h.factor as eur_hab_real,
        h.anio_base
    from hab h
    join partidas p on p.lado = h.lado and p.instrumento = h.instrumento
),

otros as (
    -- resto de activos financieros hasta el total
    select
        cod_pais, any_value(pais) as pais, fecha, anio, trimestre,
        'otros_financieros' as partida_id,
        'Seguros, pensiones y otros activos financieros' as partida,
        8 as orden,
        'Activo' as lado,
        max(case when partida_id = 'activos_totales' then eur_hab end)
          - sum(case when lado = 'Activo' and partida_id <> 'activos_totales' then eur_hab else 0 end) as eur_hab,
        max(case when partida_id = 'activos_totales' then eur_hab_real end)
          - sum(case when lado = 'Activo' and partida_id <> 'activos_totales' then eur_hab_real else 0 end) as eur_hab_real,
        max(anio_base) as anio_base
    from valores
    group by cod_pais, fecha, anio, trimestre
    having max(case when partida_id = 'activos_totales' then eur_hab end) is not null
       -- solo si están los siete componentes: si falta alguno, el resto no sería «otros»
       and count(case when lado = 'Activo' and partida_id <> 'activos_totales' then 1 end) = 7
)

select * from valores
union all
select * from otros
order by cod_pais, fecha, orden
