-- Elaboración propia: tipo medio del IRPF que corresponde a una misma renta en euros
-- constantes (de anio_base) en cada año, para ver si a igual poder adquisitivo se paga más o
-- menos (efecto de la inflación sobre tramos y mínimos sin deflactar, más los cambios de ley).
-- Método: en cada año se forman grupos sin solapes (deciles 1 a 9, decil 10 sin el 1 %
-- superior, 1 % sin el 0,1 %, 0,1 % sin el 0,01 % y 0,01 %), se calcula su rendimiento medio
-- por declaración en euros constantes y su tipo medio (cuota / rendimientos), y se interpola
-- linealmente el tipo medio para cada renta de referencia entre los dos grupos cuyo
-- rendimiento medio la rodean. Fuera del intervalo de los grupos queda NULL. España (régimen
-- común), declaraciones con cuota. Ver docs/elaboracion-propia/impuestos.md.
with d as (
    select * from {{ ref('impuestos_irpf_deciles') }} where nivel = 'pais'
),

tramo_alto as (
    -- quita a cada cuantil alto el siguiente, que está dentro de él
    select
        a.anio,
        a.orden,
        a.declarantes - coalesce(b.declarantes, 0) as declarantes,
        a.rendimientos_meur - coalesce(b.rendimientos_meur, 0) as rendimientos_meur,
        a.cuota_meur - coalesce(b.cuota_meur, 0) as cuota_meur
    from d a
    left join d b on b.anio = a.anio and b.orden = case a.orden when 10 then 11 when 11 then 12 when 12 then 13 end
    where a.orden >= 10
),

grupos as (
    select anio, orden, declarantes, rendimientos_meur, cuota_meur from d where orden <= 9
    union all
    select * from tramo_alto
),

medias as (
    select
        g.anio,
        g.orden,
        g.rendimientos_meur * 1e6 / nullif(g.declarantes, 0) * f.factor as rend_medio_real,
        100 * g.cuota_meur / nullif(g.rendimientos_meur, 0) as tipo_medio_pct,
        f.factor,
        f.anio_base
    from grupos g
    join {{ ref('deflactor') }} f on f.anio = g.anio
),

referencias as (
    select unnest([12000, 20000, 30000, 45000, 60000, 100000, 200000]) as renta_eur_real
),

pares as (
    select
        m1.anio,
        r.renta_eur_real,
        m1.rend_medio_real as x1, m1.tipo_medio_pct as y1,
        m2.rend_medio_real as x2, m2.tipo_medio_pct as y2,
        m1.factor, m1.anio_base,
        row_number() over (partition by m1.anio, r.renta_eur_real order by m1.rend_medio_real desc) as rn
    from medias m1
    join medias m2 on m2.anio = m1.anio and m2.orden = (
        select min(m3.orden) from medias m3 where m3.anio = m1.anio and m3.rend_medio_real > m1.rend_medio_real
    )
    cross join referencias r
    where m1.rend_medio_real <= r.renta_eur_real and m2.rend_medio_real >= r.renta_eur_real
)

select
    anio,
    renta_eur_real,
    renta_eur_real / factor as renta_eur,
    y1 + (y2 - y1) * (renta_eur_real - x1) / nullif(x2 - x1, 0) as tipo_medio_pct,
    anio_base
from pares
where rn = 1
