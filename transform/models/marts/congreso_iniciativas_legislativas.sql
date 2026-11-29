-- Iniciativas legislativas del Congreso (proyectos y proposiciones de ley, iniciativa popular),
-- legislaturas X-XV: una fila por iniciativa con su origen, su resultado y cuánto tardó.
-- origen por el código de expediente: 121 proyecto de ley (Gobierno), 122 proposición de ley de
--   grupos parlamentarios, 123 de diputados, 124 del Senado, 125 de comunidades autónomas,
--   120 iniciativa legislativa popular. Quedan fuera la convalidación de decretos-ley (130, ver
--   gobierno_decretos_ley), las reformas de estatutos (127) y otros expedientes.
-- estado: agrupa el «resultado de la tramitación» del Congreso.
-- dias_tramitacion (solo aprobadas): del registro al día 15 del mes de cierre. El buscador se
--   consulta por mes de cierre, así que el error es de ±15 días.
-- es_organica: el título dice «Ley Orgánica» o termina en «(Orgánica)».
with i as (
    select
        legislatura,
        id_iniciativa,
        left(id_iniciativa, 3) as expediente,
        titulo,
        autor,
        fecha_presentada,
        fecha_calificada,
        mes_cierre,
        resultado
    from {{ source('raw_congreso', 'congreso_iniciativas') }}
    where left(id_iniciativa, 3) in ('120', '121', '122', '123', '124', '125')
    qualify row_number() over (partition by legislatura, id_iniciativa order by mes_cierre desc nulls last) = 1
)
select
    i.legislatura,
    l.legislatura_romano,
    i.id_iniciativa,
    case i.expediente
        when '121' then 'Proyecto de ley del Gobierno'
        when '122' then 'Proposición de grupos parlamentarios'
        when '123' then 'Proposición de diputados'
        when '124' then 'Proposición del Senado'
        when '125' then 'Proposición de comunidades autónomas'
        when '120' then 'Iniciativa legislativa popular'
    end as origen,
    i.titulo,
    i.autor,
    (lower(strip_accents(i.titulo)) like '%ley organica%' or lower(strip_accents(i.titulo)) like '%(organica)%') as es_organica,
    i.fecha_presentada,
    i.mes_cierre,
    cast(year(i.mes_cierre) as integer) as anio_cierre,
    i.resultado,
    case
        when i.resultado like 'Aprobado%' then 'Aprobada'
        when i.resultado like 'Caducado%' or i.resultado like 'Trasladado%' then 'Caducada'
        when i.resultado like 'Rechazado%' or i.resultado like 'Deca%' then 'Rechazada'
        when i.resultado like 'Retirado%' then 'Retirada'
        when i.resultado like 'Inadmitido%' then 'No admitida'
        when i.resultado like 'Subsumido%' then 'Unida a otra'
        when i.resultado = '' or i.mes_cierre is null then 'Sin cerrar'
        else 'Otro'
    end as estado,
    i.resultado like 'Aprobado%' as aprobada,
    case when i.resultado like 'Aprobado%' and i.mes_cierre is not null
        then date_diff('day', i.fecha_presentada, i.mes_cierre + interval 14 day) end as dias_tramitacion
from i
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = i.legislatura
order by i.legislatura, i.id_iniciativa
