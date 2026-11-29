-- Votaciones del Pleno del Congreso, legislaturas X-XV: una fila por votación con su tipo,
-- resultado y lo que votó el grupo del presidente del Gobierno.
-- posicion_gobierno: posición mayoritaria del grupo parlamentario del presidente del Gobierno ese
--   día (seed congreso_gobiernos); NULL en las votaciones por asentimiento.
-- gobierno_pierde: el grupo del presidente votó Sí y la votación se rechazó, o votó No y se aprobó.
--   (Una abstención del grupo del Gobierno no cuenta como derrota.)
-- Elaboración propia a partir de los datos abiertos de votaciones del Congreso.
select
    v.legislatura,
    v.fecha,
    cast(year(v.fecha) as integer) as anio,
    v.id_votacion,
    v.sesion,
    v.numero,
    v.tipo,
    left(v.titulo, 200) as titulo,
    left(v.texto, 400) as texto,
    v.asentimiento,
    v.requiere_mayoria_absoluta,
    v.a_favor,
    v.en_contra,
    v.abstenciones,
    v.no_votan,
    v.resultado,
    v.resultado = 'Aprobada' as aprobada,
    v.presidente,
    v.partido_presidente,
    v.en_funciones,
    g.posicion as posicion_gobierno,
    case
        when g.posicion = 'Sí' then v.resultado = 'Rechazada'
        when g.posicion = 'No' then v.resultado = 'Aprobada'
        else false
    end as gobierno_pierde
from {{ ref('stg_congreso_votaciones') }} v
left join {{ ref('stg_congreso_votos_grupo') }} g
    on g.id_votacion = v.id_votacion and g.grupo_siglas = v.grupo_presidente and not v.asentimiento
order by v.fecha, v.sesion, v.numero
