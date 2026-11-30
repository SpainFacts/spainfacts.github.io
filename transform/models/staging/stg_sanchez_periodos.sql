-- El Gobierno de Sánchez en cifras: valores mensuales o trimestrales de los indicadores que
-- tienen dato más frecuente que el anual (seed sanchez_subanual), ya ajustados por población si
-- el seed lo pide (población residente de España a 1 de enero del año, o la última disponible).
-- Sirven para tomar como punto de partida el último mes o trimestre cerrado antes de la toma de
-- posesión, en vez del año anterior completo. La consulta la genera la macro
-- sanchez_extraer_periodos.
--
-- Tablas de origen:
-- depends_on: {{ ref('afiliacion_mensual') }}
-- depends_on: {{ ref('dependencia_mensual') }}
-- depends_on: {{ ref('mercado_ipc_mensual') }}
-- depends_on: {{ ref('mercado_paro_trimestral') }}
with brutos as (
    {{ sanchez_extraer_periodos(ref('sanchez_subanual')) }}
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    b.indicador_id,
    s.frecuencia,
    s.sin_estacionalidad,
    b.fecha,
    -- fin_periodo: primer día del periodo siguiente (el periodo está cerrado si fin_periodo <= fecha)
    cast(b.fecha + case when s.frecuencia = 'mensual' then interval 1 month else interval 3 month end as date)
        as fin_periodo,
    b.valor_bruto
        / case when s.por_habitantes is not null then p.poblacion / s.por_habitantes else 1 end
        as valor
from brutos b
join {{ ref('sanchez_subanual') }} s using (indicador_id)
asof left join poblacion p on p.anio <= year(b.fecha)
where b.valor_bruto is not null
