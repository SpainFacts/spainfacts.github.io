-- El Gobierno de Sánchez en cifras: una fila por indicador con el punto de partida, el último
-- dato, el cambio en el periodo y tres contextos (la UE en el mismo periodo, la tendencia previa
-- y los años de la pandemia). Elaboración propia sobre tablas oficiales ya publicadas; método en
-- docs/elaboracion-propia/gobierno-sanchez.md.
--
-- Las fechas del mandato están en un único sitio, el seed sanchez_mandato (fecha_inicio,
-- fecha_fin). Para hacer el mismo balance de otro presidente basta con cambiar esa fila.
--
-- Último dato: lo más reciente que exista, como mucho hasta el final del mandato.
--   * Series anuales (catálogo): el último año completo (como en cifras_indicadores).
--   * Indicadores del seed sanchez_subanual (stg_sanchez_periodos), según su modo:
--       ultimo      el último mes, trimestre o semestre publicado (tasas, precios, stocks); en
--                   los anuales con dato del año en curso ya fijado (salario mínimo), ese año.
--       doce_meses  los doce meses que acaban en el último mes o trimestre publicado (flujos).
--       acumulado   de enero al último mes publicado del año (tasas mensuales estacionales).
-- Punto de partida: el último periodo CERRADO antes de la toma de posesión.
--   * Series anuales: el año anterior a la toma de posesión (2017). Si la serie no es anual
--     (PISA, elecciones, Encuesta Financiera de las Familias), el último dato de los tres años
--     anteriores (columna periodo_partida).
--   * ultimo y doce_meses: el último mes, trimestre o ventana de doce meses que terminó antes de
--     la toma de posesión (mayo de 2018, primer trimestre de 2018, doce meses hasta mayo de 2018).
--   * acumulado: el mismo tramo de meses del año de partida (p. ej. enero-septiembre de 2017).
-- cubre_mandato = false si el último dato es anterior al año previo al final (dato_hasta lo dice).
-- evolucion: 'Sin valoración' (neutro), 'Estable' (el cambio es menor que el cambio típico de un
--   año al siguiente: mediana de |valor(t) − valor(t−1)| de toda la serie anual), 'Mejora' o
--   'Empeora' según el sentido. 'Sin dato' si falta el punto de partida o el último dato.
-- Tendencia previa: el cambio de la serie anual en un periodo de la misma longitud que el del
--   mandato (último año − año de partida) que acaba en el año de partida; si no hay dato justo en
--   el año de inicio, el más cercano a esa longitud (al menos tres años). Mismo umbral.
-- Pandemia: valores anuales de 2019 (último año previo), 2020 y 2021.
-- Mismo mes o trimestre: en las series del modo ultimo con estación (mensuales, trimestrales,
--   semestrales), el último dato del mismo mes o trimestre que el de partida.
with mandato as (
    select
        presidente,
        fecha_inicio,
        fecha_fin,
        year(fecha_inicio) - 1 as anio_partida,
        year(fecha_fin + interval 1 day) - 1 as anio_fin_max
    from {{ ref('sanchez_mandato') }}
),

catalogo as (
    select * from {{ ref('stg_sanchez_catalogo') }}
),

subanual as (
    select indicador_id, modo, frecuencia, sin_estacionalidad from {{ ref('sanchez_subanual') }}
),

serie as (
    select indicador_id, anio, valor, anio_base from {{ ref('sanchez_series') }}
),

cambio_tipico as (
    select indicador_id, median(cambio) as cambio_tipico
    from (
        select indicador_id, abs(valor - lag(valor) over (partition by indicador_id order by anio)) as cambio
        from serie
    )
    where cambio is not null
    group by indicador_id
),

-- Serie anual: partida y último dato
partida_anual as (
    select s.indicador_id, s.anio, s.valor
    from serie s, mandato m
    where s.anio between m.anio_partida - 3 and m.anio_partida
    qualify row_number() over (partition by s.indicador_id order by s.anio desc) = 1
),

ultimo_anual as (
    select s.indicador_id, s.anio, s.valor, s.anio_base
    from serie s, mandato m
    where s.anio > m.anio_partida and s.anio <= m.anio_fin_max
    qualify row_number() over (partition by s.indicador_id order by s.anio desc) = 1
),

-- Indicadores con dato más reciente que el último año completo (stg_sanchez_periodos)
periodos as (
    select p.*
    from {{ ref('stg_sanchez_periodos') }} p
    where p.valor is not null and isfinite(p.valor)
),

ultimo_sub as (
    select p.*
    from periodos p, mandato m
    where p.fecha_hasta > m.fecha_inicio
      and (p.fecha_hasta <= m.fecha_fin + interval 1 day or (p.frecuencia = 'anual' and p.fecha_desde <= m.fecha_fin))
    qualify row_number() over (partition by p.indicador_id order by p.fecha_hasta desc, p.fecha_desde) = 1
),

partida_sub as (
    select p.*
    from periodos p
    cross join mandato m
    left join ultimo_sub u using (indicador_id)
    where case
        when p.modo = 'acumulado'
            then year(p.fecha) = m.anio_partida
             and p.fecha_desde = make_date(m.anio_partida, 1, 1)
             and month(p.fecha) = month(u.fecha)
        else p.fecha_hasta <= m.fecha_inicio
    end
    qualify row_number() over (partition by p.indicador_id order by p.fecha_hasta desc, p.fecha_desde) = 1
),

mismo_sub as (
    select p.*
    from periodos p
    join partida_sub ps using (indicador_id)
    cross join mandato m
    where p.modo = 'ultimo'
      and p.frecuencia in ('mensual', 'trimestral', 'semestral')
      and p.fecha > ps.fecha
      and p.fecha_hasta <= m.fecha_fin + interval 1 day
      and month(p.fecha) = month(ps.fecha)
    qualify row_number() over (partition by p.indicador_id order by p.fecha desc) = 1
),

-- Tendencia previa (serie anual): periodo de la misma longitud que acaba en el año de partida
previa as (
    select
        pa.indicador_id,
        s.anio as anio_previo_inicio,
        s.valor as valor_previo_inicio
    from partida_anual pa
    join ultimo_anual ua using (indicador_id)
    join serie s on s.indicador_id = pa.indicador_id and s.anio <= pa.anio - 3
    qualify row_number() over (
        partition by pa.indicador_id
        order by abs((pa.anio - s.anio) - (ua.anio - pa.anio)), s.anio
    ) = 1
),

pandemia as (
    select
        indicador_id,
        max(valor) filter (where anio = 2019) as valor_2019,
        max(valor) filter (where anio = 2020) as valor_2020,
        max(valor) filter (where anio = 2021) as valor_2021
    from serie
    group by indicador_id
),

juntos as (
    select
        c.*,
        coalesce(sa.frecuencia, 'anual') as frecuencia,
        coalesce(sa.modo, 'anual') as modo,
        coalesce(sa.sin_estacionalidad, true) as sin_estacionalidad,
        -- partida
        case when sa.indicador_id is not null then year(ps.fecha) else pa.anio end as anio_partida,
        case when sa.indicador_id is not null then ps.periodo else cast(pa.anio as varchar) end as periodo_partida,
        case when sa.indicador_id is not null then ps.fecha else make_date(pa.anio, 1, 1) end as fecha_partida,
        case when sa.indicador_id is not null then ps.valor else pa.valor end as valor_partida,
        -- último dato
        case when sa.indicador_id is not null then us.anio else ua.anio end as anio_ultimo,
        case when sa.indicador_id is not null then us.periodo else cast(ua.anio as varchar) end as periodo_ultimo,
        case when sa.indicador_id is not null then us.fecha else make_date(ua.anio, 1, 1) end as fecha_ultimo,
        case when sa.indicador_id is not null then us.valor else ua.valor end as valor_ultimo,
        ua.anio_base,
        -- mismo mes o trimestre
        ms.periodo as periodo_mismo,
        ms.valor as valor_mismo,
        -- tendencia previa (anual)
        pa.anio as anio_previo_fin,
        pa.valor as valor_previo_fin,
        pv.anio_previo_inicio,
        pv.valor_previo_inicio,
        pd.valor_2019,
        pd.valor_2020,
        pd.valor_2021,
        t.cambio_tipico,
        m.presidente,
        m.fecha_inicio,
        m.fecha_fin,
        m.anio_fin_max
    from catalogo c
    cross join mandato m
    left join subanual sa using (indicador_id)
    left join partida_anual pa using (indicador_id)
    left join ultimo_anual ua using (indicador_id)
    left join partida_sub ps using (indicador_id)
    left join ultimo_sub us using (indicador_id)
    left join mismo_sub ms using (indicador_id)
    left join previa pv using (indicador_id)
    left join pandemia pd using (indicador_id)
    left join cambio_tipico t using (indicador_id)
),

calculado as (
    select
        *,
        valor_ultimo - valor_partida as dif,
        100.0 * (valor_ultimo - valor_partida) / nullif(abs(valor_partida), 0) as var_pct,
        valor_mismo - valor_partida as dif_mismo,
        valor_previo_fin - valor_previo_inicio as dif_previa,
        100.0 * (valor_previo_fin - valor_previo_inicio) / nullif(abs(valor_previo_inicio), 0) as var_previa_pct,
        anio_ultimo >= anio_fin_max as cubre_mandato
    from juntos
)

select
    k.indicador_id,
    k.tema,
    k.orden_tema,
    k.orden,
    k.nombre,
    k.unidad,
    k.decimales,
    k.sentido,
    k.motivo_sentido,
    k.variacion,
    k.catalogo,
    k.frecuencia,
    k.modo,
    k.sin_estacionalidad,
    k.anio_partida,
    k.periodo_partida,
    k.fecha_partida,
    k.valor_partida,
    k.anio_ultimo,
    k.periodo_ultimo,
    k.fecha_ultimo,
    k.valor_ultimo,
    k.anio_base,
    k.cubre_mandato,
    case when not k.cubre_mandato then k.anio_ultimo end as dato_hasta,
    k.dif,
    k.var_pct,
    k.cambio_tipico,
    case
        when k.valor_partida is null or k.valor_ultimo is null then 'Sin dato'
        when k.sentido = 'neutro' then 'Sin valoración'
        when abs(k.dif) < coalesce(k.cambio_tipico, 0) then 'Estable'
        when (k.dif > 0) = (k.sentido = 'positivo') then 'Mejora'
        else 'Empeora'
    end as evolucion,
    k.periodo_mismo,
    k.valor_mismo,
    k.dif_mismo,
    k.anio_previo_inicio,
    k.valor_previo_inicio,
    k.anio_previo_fin,
    k.valor_previo_fin,
    k.dif_previa,
    k.var_previa_pct,
    case
        when k.valor_previo_inicio is null or k.valor_previo_fin is null then 'Sin serie previa'
        when k.sentido = 'neutro' then 'Sin valoración'
        when abs(k.dif_previa) < coalesce(k.cambio_tipico, 0) then 'Estable'
        when (k.dif_previa > 0) = (k.sentido = 'positivo') then 'Mejoraba'
        else 'Empeoraba'
    end as evolucion_previa,
    k.valor_2019,
    k.valor_2020,
    k.valor_2021,
    e.europa_id,
    e.unidad_europa,
    e.fuente_europa,
    e.anio_ue_partida,
    e.anio_ue_fin,
    e.es_ue_partida,
    e.es_ue_fin,
    e.ue_partida,
    e.ue_fin,
    e.ue_media_simple,
    e.cambio_es as cambio_es_ue,
    e.cambio_ue,
    e.dif_es_ue,
    e.comparacion_ue,
    e.puesto_ue_partida,
    e.n_paises_ue_partida,
    e.puesto_ue_fin,
    e.n_paises_ue_fin,
    k.fuente,
    k.url_fuente,
    k.pagina,
    k.tabla as tabla_origen,
    k.presidente,
    k.fecha_inicio,
    k.fecha_fin
from calculado k
left join {{ ref('sanchez_europa') }} e using (indicador_id)
order by k.orden
