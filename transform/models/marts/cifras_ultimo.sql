-- España en cifras: una fila por indicador con su último dato, las variaciones a 1, 5 y 10
-- años, los extremos de la serie, la posición en la UE (cifras_europa) y la clasificación
-- «qué ha mejorado y qué ha empeorado en diez años». Elaboración propia; método en
-- docs/elaboracion-propia/cifras.md.
--
-- evolucion_10:
--   'Sin serie de diez años'  no hay dato de hace 10 años (con holgura de 2).
--   'Sin valoración'          indicador neutro: subir o bajar no es en sí mejor ni peor.
--   'Estable'                 el cambio en diez años es menor que el cambio típico de un
--                             periodo al siguiente (mediana del valor absoluto de las
--                             diferencias entre observaciones consecutivas de toda la serie).
--   'Mejora' / 'Empeora'      según el signo del cambio y el sentido del indicador.
with serie as (
    select * from {{ ref('cifras_indicadores') }}
),

resumen as (
    select
        indicador_id,
        min(anio) as anio_inicio,
        count(*) as n_anios,
        max(valor) as maximo,
        arg_max(anio, valor) as anio_maximo,
        min(valor) as minimo,
        arg_min(anio, valor) as anio_minimo
    from serie
    group by indicador_id
),

cambios as (
    select
        indicador_id,
        abs(valor - lag(valor) over (partition by indicador_id order by anio)) as cambio
    from serie
),

cambio_tipico as (
    select indicador_id, median(cambio) as cambio_tipico
    from cambios
    where cambio is not null
    group by indicador_id
),

ultimo as (
    select *
    from serie
    qualify row_number() over (partition by indicador_id order by anio desc) = 1
)

select
    u.indicador_id,
    u.tema,
    u.orden_tema,
    u.orden,
    u.nombre,
    u.unidad,
    u.decimales,
    u.sentido,
    u.variacion,
    u.anio,
    u.valor,
    u.anio_base,
    u.valor_1,
    u.anio_5,
    u.valor_5,
    u.anio_10,
    u.valor_10,
    u.dif_1,
    u.dif_5,
    u.dif_10,
    u.var_1_pct,
    u.var_5_pct,
    u.var_10_pct,
    r.anio_inicio,
    r.n_anios,
    r.maximo,
    r.anio_maximo,
    r.minimo,
    r.anio_minimo,
    t.cambio_tipico,
    case
        when u.valor_10 is null then 'Sin serie de diez años'
        when u.sentido = 'neutro' then 'Sin valoración'
        when abs(u.dif_10) < coalesce(t.cambio_tipico, 0) then 'Estable'
        when (u.dif_10 > 0) = (u.sentido = 'positivo') then 'Mejora'
        else 'Empeora'
    end as evolucion_10,
    e.anio as anio_ue,
    e.valor_espana as valor_espana_ue,
    e.puesto_ue,
    e.n_paises_ue,
    e.orden_puesto,
    e.valor_ue27,
    e.valor_alemania,
    e.valor_francia,
    e.valor_italia,
    e.valor_portugal,
    e.unidad_europa,
    e.fuente_europa,
    u.tabla_origen,
    u.tema_origen,
    u.fuente,
    u.url_fuente,
    u.pagina
from ultimo u
join resumen r using (indicador_id)
left join cambio_tipico t using (indicador_id)
left join {{ ref('cifras_europa') }} e using (indicador_id)
order by u.orden
