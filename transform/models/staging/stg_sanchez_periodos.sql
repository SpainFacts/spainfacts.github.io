-- El Gobierno de Sánchez en cifras: puntos de partida y últimos datos posibles de los indicadores
-- cuyo último dato no sale de la serie anual completa (seed sanchez_subanual). Una fila por
-- indicador y «punto» (un periodo o una ventana de periodos), ya ajustada por población, hogares
-- o inflación si el seed lo pide. La consulta de origen la genera la macro
-- sanchez_extraer_periodos. Según la columna modo del seed:
--   ultimo      el propio periodo (mes, trimestre, semestre o año): tasas, precios y stocks.
--   doce_meses  la suma de los doce meses (cuatro trimestres) que acaban en cada periodo: flujos
--               que se suman por año. Si el seed da peso_expr, sum(valor) / sum(peso) (medias).
--               Si la fila ya trae su ventana (desde_expr), se usa tal cual.
--   acumulado   de enero al mes de cada periodo del mismo año: sum(valor) / sum(peso). Para
--               tasas mensuales ruidosas o estacionales; el punto de partida es el mismo tramo de
--               meses del año de partida.
-- periodo es la etiqueta que traduce la página: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
-- 'AAAA-M01-MMM' (acumulado de enero a MMM) o '12M-AAAA-MM' (doce meses hasta AAAA-MM).
-- Población residente a 1 de enero (la del año del final del punto o la última disponible);
-- hogares de desahucios_lanzamientos_anual; deflactor del IPC (factor del año; en el año en
-- curso, el de los meses publicados).
--
-- Tablas de origen:
-- depends_on: {{ ref('afiliacion_mensual') }}
-- depends_on: {{ ref('afiliacion_smi') }}
-- depends_on: {{ ref('calor_espana_diario') }}
-- depends_on: {{ ref('dependencia_mensual') }}
-- depends_on: {{ ref('desahucios_lanzamientos_trimestral') }}
-- depends_on: {{ ref('deuda_mensual') }}
-- depends_on: {{ ref('economia_pib_trimestral') }}
-- depends_on: {{ ref('economia_salarios') }}
-- depends_on: {{ ref('electricidad_diaria') }}
-- depends_on: {{ ref('luz_europa_precios') }}
-- depends_on: {{ ref('mercado_ipc_mensual') }}
-- depends_on: {{ ref('mercado_paro_trimestral') }}
-- depends_on: {{ ref('movilidad_matriculaciones_mensual') }}
-- depends_on: {{ ref('movilidad_transporte_modos') }}
-- depends_on: {{ ref('pensiones_mensual') }}
-- depends_on: {{ ref('stg_sanchez_cruces') }}
-- depends_on: {{ ref('vivienda_ipv') }}
with brutos as (
    {{ sanchez_extraer_periodos(ref('sanchez_subanual')) }}
),

seed as (
    select * from {{ ref('sanchez_subanual') }}
),

base as (
    select
        b.indicador_id,
        s.modo,
        s.frecuencia,
        b.fecha_desde,
        b.fecha,
        cast(b.fecha + case s.frecuencia
            when 'mensual' then interval 1 month
            when 'trimestral' then interval 3 month
            when 'semestral' then interval 6 month
            else interval 12 month
        end as date) as fecha_hasta,
        b.num,
        b.peso
    from brutos b
    join seed s using (indicador_id)
    where b.num is not null and (s.peso_expr is null or b.peso is not null)
),

-- El periodo tal cual, o una ventana ya calculada en el origen
directos as (
    select indicador_id, fecha_desde, fecha, fecha_hasta, num / coalesce(peso, 1) as valor_bruto
    from base
    where modo = 'ultimo' or fecha_desde < fecha
),

doce as (
    select indicador_id, fecha_desde, fecha, fecha_hasta, s_num / coalesce(s_peso, 1) as valor_bruto
    from (
        select
            indicador_id,
            frecuencia,
            fecha,
            fecha_hasta,
            min(fecha) over w as fecha_desde,
            count(*) over w as n,
            sum(num) over w as s_num,
            sum(peso) over w as s_peso
        from base
        where modo = 'doce_meses' and fecha_desde = fecha
        window w as (partition by indicador_id order by fecha range between interval 11 month preceding and current row)
    )
    where n = case frecuencia when 'mensual' then 12 when 'trimestral' then 4 when 'semestral' then 2 else 1 end
),

acumulado as (
    select indicador_id, fecha_desde, fecha, fecha_hasta, s_num / coalesce(s_peso, 1) as valor_bruto
    from (
        select
            indicador_id,
            frecuencia,
            fecha,
            fecha_hasta,
            make_date(year(fecha), 1, 1) as fecha_desde,
            count(*) over w as n,
            sum(num) over w as s_num,
            sum(peso) over w as s_peso
        from base
        where modo = 'acumulado'
        window w as (partition by indicador_id, year(fecha) order by fecha rows between unbounded preceding and current row)
    )
    where n = case frecuencia when 'mensual' then month(fecha) when 'trimestral' then quarter(fecha) else 1 end
),

puntos as (
    select * from directos
    union all
    select * from doce
    union all
    select * from acumulado
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),

hogares as (
    select anio, hogares
    from {{ ref('desahucios_lanzamientos_anual') }}
    where nivel = 'pais' and hogares is not null
),

con_anio as (
    select p.*, year(p.fecha_hasta - interval 1 day) as anio_fin
    from puntos p
)

select
    c.indicador_id,
    s.modo,
    s.frecuencia,
    s.sin_estacionalidad,
    c.fecha_desde,
    c.fecha,
    -- primer día después del punto (el punto está cerrado si fecha_hasta <= la fecha)
    c.fecha_hasta,
    cast(c.anio_fin as integer) as anio,
    case
        when date_diff('month', c.fecha_desde, c.fecha_hasta) = 12 and month(c.fecha_desde) = 1
            then strftime(c.fecha_desde, '%Y')
        when s.modo = 'acumulado'
            then strftime(c.fecha, '%Y') || '-M01-M' || strftime(c.fecha_hasta - interval 1 day, '%m')
        when s.modo = 'doce_meses'
            then '12M-' || strftime(c.fecha_hasta - interval 1 day, '%Y-%m')
        when s.frecuencia = 'mensual' then strftime(c.fecha, '%Y-%m')
        when s.frecuencia = 'trimestral' then strftime(c.fecha, '%Y') || '-T' || cast(quarter(c.fecha) as varchar)
        when s.frecuencia = 'semestral'
            then strftime(c.fecha, '%Y') || '-S' || case when month(c.fecha) <= 6 then '1' else '2' end
        else strftime(c.fecha, '%Y')
    end as periodo,
    c.valor_bruto
        * case when s.deflactar then d.factor else 1 end
        / case
            when s.por_habitantes is null then 1
            when s.denominador = 'hogares' then h.hogares / s.por_habitantes
            else p.poblacion / s.por_habitantes
        end
        as valor
from con_anio c
join seed s using (indicador_id)
asof left join poblacion p on p.anio <= c.anio_fin
asof left join hogares h on h.anio <= c.anio_fin
asof left join {{ ref('deflactor') }} d on d.anio <= c.anio_fin
where c.valor_bruto is not null
