-- El Gobierno de Sánchez en cifras: el mismo periodo en la Unión Europea. Una fila por indicador
-- del balance que tiene una tabla europea comparable (columna europa_id del catálogo), con el
-- valor de España y de la UE-27 al principio y al final del mandato, el cambio de cada uno, la
-- diferencia España − UE y el puesto de España entre los 27 al principio y al final.
--
-- Fuentes europeas: internacional_europa (Eurostat), transparencia_internacional (europa_id con
-- prefijo 'ti:') y las tablas del seed sanchez_europa_fuentes (prefijo 'x:'). La cifra de España
-- en la fuente europea puede no coincidir con la nacional del catálogo (otra definición u otra
-- revisión): el cambio de España aquí es el de la fuente europea, para comparar igual con igual.
--
-- Reglas (fechas del seed sanchez_mandato):
--   * Año de partida: el último año con dato de España y de la UE que sea, como mucho, el año
--     anterior a la toma de posesión (y no más de tres años antes).
--   * Año final: el último con dato de España y de la UE cuyo 31 de diciembre no pase del final
--     del mandato.
--   * Valor de la UE: el agregado UE-27 de la fuente; si la fuente no lo da (índices de
--     gobernanza, salario mínimo), la media simple de los Estados miembros con dato, siempre que
--     haya al menos 20 (ue_media_simple = true).
--   * Cambio: diferencia en la unidad del indicador (variacion 'absoluta') o variación en %
--     ('relativa'), igual que en sanchez_indicadores.
--   * comparacion_ue: 'Sin valoración' si el indicador es neutro; 'Similar a la UE' si la
--     diferencia de cambios es menor que el cambio típico de un año al siguiente de la serie
--     europea de España (mediana); si no, 'Mejor que la UE' o 'Peor que la UE' según el sentido.
--   * Puesto: 1 = el mejor según el sentido (el valor más bajo si subir es peor); en los neutros,
--     1 = el valor más alto. Solo con al menos 20 Estados miembros con dato ese año.
with mandato as (
    select
        year(fecha_inicio) - 1 as anio_partida,
        year(fecha_fin + interval 1 day) - 1 as anio_fin_max
    from {{ ref('sanchez_mandato') }}
),

catalogo as (
    select indicador_id, europa_id, sentido, variacion
    from {{ ref('stg_sanchez_catalogo') }}
    where europa_id is not null
),

valores as (
    select
        indicador_id as europa_id,
        cod_pais,
        es_ue and not es_agregado as es_miembro,
        anio,
        valor
    from {{ ref('internacional_europa') }}
    where valor is not null
    union all
    select
        'ti:' || indicador_id,
        cod_pais,
        es_ue and not es_agregado,
        anio,
        valor
    from {{ ref('transparencia_internacional') }}
    where valor is not null
    union all
    select
        e.europa_id,
        e.cod_pais,
        coalesce(p.es_ue and not p.es_agregado, false),
        e.anio,
        e.valor
    from {{ ref('stg_sanchez_europa') }} e
    left join {{ ref('paises_iso') }} p using (cod_pais)
    where e.valor is not null
),

textos as (
    select indicador_id as europa_id, nombre, unidad, fuente
    from {{ ref('internacional_indicadores') }}
    where ambito = 'europa'
    union all
    select 'ti:' || indicador_id, any_value(nombre), any_value(unidad), any_value(fuente)
    from {{ ref('transparencia_internacional') }}
    group by indicador_id
    union all
    select europa_id, nombre, unidad, fuente
    from {{ ref('sanchez_europa_fuentes') }}
),

anual as (
    select
        c.indicador_id,
        v.anio,
        max(v.valor) filter (where v.cod_pais = 'ES') as es,
        max(v.valor) filter (where v.cod_pais = 'EU27_2020') as ue_agregado,
        avg(v.valor) filter (where v.es_miembro) as ue_media,
        count(*) filter (where v.es_miembro) as n_miembros
    from catalogo c
    join valores v on v.europa_id = c.europa_id
    group by c.indicador_id, v.anio
),

comparable as (
    select
        indicador_id,
        anio,
        es,
        coalesce(ue_agregado, case when n_miembros >= 20 then ue_media end) as ue,
        ue_agregado is null as ue_media_simple
    from anual
    where es is not null
      and coalesce(ue_agregado, case when n_miembros >= 20 then ue_media end) is not null
),

partida as (
    select c.indicador_id, max(c.anio) as anio
    from comparable c, mandato m
    where c.anio between m.anio_partida - 3 and m.anio_partida
    group by c.indicador_id
),

fin as (
    select c.indicador_id, max(c.anio) as anio
    from comparable c, mandato m
    where c.anio > m.anio_partida and c.anio <= m.anio_fin_max
    group by c.indicador_id
),

-- Cambio típico de la serie europea de España: mediana del cambio de un año al siguiente
-- (en la unidad o en %, según la variación del indicador)
cambios_es as (
    select
        a.indicador_id,
        case
            when c.variacion = 'relativa'
                then 100.0 * (a.es - lag(a.es) over w) / nullif(abs(lag(a.es) over w), 0)
            else a.es - lag(a.es) over w
        end as cambio
    from anual a
    join catalogo c using (indicador_id)
    where a.es is not null
    window w as (partition by a.indicador_id order by a.anio)
),

cambio_tipico as (
    select indicador_id, median(abs(cambio)) as umbral
    from cambios_es
    where cambio is not null
    group by indicador_id
),

puestos as (
    select
        c.indicador_id,
        v.anio,
        v.cod_pais,
        rank() over (
            partition by c.indicador_id, v.anio
            order by case when c.sentido = 'negativo' then v.valor else -v.valor end
        ) as puesto,
        count(*) over (partition by c.indicador_id, v.anio) as n_paises
    from catalogo c
    join valores v on v.europa_id = c.europa_id and v.es_miembro
),

base as (
    select
        c.indicador_id,
        c.europa_id,
        c.sentido,
        c.variacion,
        p.anio as anio_ue_partida,
        f.anio as anio_ue_fin,
        cp.es as es_ue_partida,
        cf.es as es_ue_fin,
        cp.ue as ue_partida,
        cf.ue as ue_fin,
        cp.ue_media_simple or cf.ue_media_simple as ue_media_simple,
        case
            when c.variacion = 'relativa' then 100.0 * (cf.es - cp.es) / nullif(abs(cp.es), 0)
            else cf.es - cp.es
        end as cambio_es,
        case
            when c.variacion = 'relativa' then 100.0 * (cf.ue - cp.ue) / nullif(abs(cp.ue), 0)
            else cf.ue - cp.ue
        end as cambio_ue,
        t.umbral
    from catalogo c
    join partida p using (indicador_id)
    join fin f using (indicador_id)
    join comparable cp on cp.indicador_id = c.indicador_id and cp.anio = p.anio
    join comparable cf on cf.indicador_id = c.indicador_id and cf.anio = f.anio
    left join cambio_tipico t on t.indicador_id = c.indicador_id
)

select
    b.indicador_id,
    b.europa_id,
    tx.nombre as nombre_europa,
    tx.unidad as unidad_europa,
    tx.fuente as fuente_europa,
    b.anio_ue_partida,
    b.anio_ue_fin,
    b.es_ue_partida,
    b.es_ue_fin,
    b.ue_partida,
    b.ue_fin,
    b.ue_media_simple,
    b.cambio_es,
    b.cambio_ue,
    b.cambio_es - b.cambio_ue as dif_es_ue,
    b.umbral as umbral_ue,
    case
        when b.sentido = 'neutro' then 'Sin valoración'
        when b.cambio_es is null or b.cambio_ue is null then null
        when abs(b.cambio_es - b.cambio_ue) < coalesce(b.umbral, 0) then 'Similar a la UE'
        when (b.cambio_es - b.cambio_ue > 0) = (b.sentido = 'positivo') then 'Mejor que la UE'
        else 'Peor que la UE'
    end as comparacion_ue,
    case when pp.n_paises >= 20 then pp.puesto end as puesto_ue_partida,
    case when pp.n_paises >= 20 then pp.n_paises end as n_paises_ue_partida,
    case when pf.n_paises >= 20 then pf.puesto end as puesto_ue_fin,
    case when pf.n_paises >= 20 then pf.n_paises end as n_paises_ue_fin,
    case when b.sentido = 'negativo' then 'de menor a mayor' else 'de mayor a menor' end as orden_puesto
from base b
left join textos tx on tx.europa_id = b.europa_id
left join puestos pp on pp.indicador_id = b.indicador_id and pp.anio = b.anio_ue_partida and pp.cod_pais = 'ES'
left join puestos pf on pf.indicador_id = b.indicador_id and pf.anio = b.anio_ue_fin and pf.cod_pais = 'ES'
order by b.indicador_id
