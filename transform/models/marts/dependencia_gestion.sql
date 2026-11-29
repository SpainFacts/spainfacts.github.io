-- Gestión del sistema de dependencia por mes y comunidad desde 2023 (IMSERSO) y
-- tiempo de espera implícito (elaboración propia).
-- Oficial (hoja 9 del informe mensual): tiempo medio en días de las resoluciones de los
-- 12 meses anteriores (solicitud -> grado, grado -> PIA, solicitud -> PIA) y número de
-- esas resoluciones (solo la primera de cada persona).
-- Implícito (ley de Little): días que tardaría en vaciarse la cola de pendientes al ritmo
-- de resolución del último año = pendientes / (resoluciones de 12 meses / 365).
--   espera_implicita_valoracion_dias = pendientes_valoracion / resol_grado_12m * 365
--   espera_implicita_pia_dias        = lista_espera / resol_pia_12m * 365
-- El oficial mide a quien ya tiene resolución; el implícito, la cola que queda.
-- Método y limitaciones: docs/elaboracion-propia/dependencia.md.
with largo as (
    select cast(fecha as date) as fecha, cod, variable, max(valor) as valor
    from {{ source('raw_dependencia', 'dependencia_saad_gestion') }}
    group by 1, 2, 3
),

ancho as (
    select
        fecha,
        cod,
        max(valor) filter (where variable = 'dias_solicitud_grado') as dias_solicitud_grado,
        max(valor) filter (where variable = 'dias_grado_pia') as dias_grado_pia,
        max(valor) filter (where variable = 'dias_solicitud_pia') as dias_solicitud_pia,
        max(valor) filter (where variable = 'resol_grado_12m') as resol_grado_12m,
        max(valor) filter (where variable = 'resol_pia_12m') as resol_pia_12m,
        max(valor) filter (where variable = 'pend_grado_6m') as pend_grado_6m,
        max(valor) filter (where variable = 'pend_pia_6m') as pend_pia_6m,
        max(valor) filter (where variable = 'pend_grado_o_pia_6m') as pend_6m,
        max(valor) filter (where variable = 'pia_sin_efectividad') as pia_sin_efectividad,
        max(valor) filter (where variable = 'sin_efectividad_motivo_ajeno') as sin_efectividad_motivo_ajeno,
        max(valor) filter (where variable = 'sin_efectividad_6m_o_mas') as sin_efectividad_6m_o_mas
    from largo
    group by 1, 2
)

select
    a.fecha,
    m.anio,
    m.mes,
    m.nivel,
    a.cod,
    m.nombre,
    m.pendientes_valoracion,
    m.lista_espera,
    m.limbo,
    cast(a.pia_sin_efectividad as bigint) as pia_sin_efectividad,
    cast(m.limbo + coalesce(a.pia_sin_efectividad, 0) as bigint) as limbo_ampliado,
    1000.0 * (m.limbo + coalesce(a.pia_sin_efectividad, 0)) / nullif(m.poblacion_65, 0) as limbo_ampliado_por_1000_mayores,
    cast(a.sin_efectividad_motivo_ajeno as bigint) as sin_efectividad_motivo_ajeno,
    cast(a.sin_efectividad_6m_o_mas as bigint) as sin_efectividad_6m_o_mas,
    cast(a.pend_grado_6m as bigint) as pendientes_grado_6m,
    cast(a.pend_pia_6m as bigint) as pendientes_pia_6m,
    cast(a.pend_6m as bigint) as pendientes_6m,
    cast(a.resol_grado_12m as bigint) as resoluciones_grado_12m,
    cast(a.resol_pia_12m as bigint) as resoluciones_pia_12m,
    a.dias_solicitud_grado,
    a.dias_grado_pia,
    a.dias_solicitud_pia,
    365.0 * m.pendientes_valoracion / nullif(a.resol_grado_12m, 0) as espera_implicita_valoracion_dias,
    365.0 * m.lista_espera / nullif(a.resol_pia_12m, 0) as espera_implicita_pia_dias,
    365.0 * m.pendientes_valoracion / nullif(a.resol_grado_12m, 0)
        + 365.0 * m.lista_espera / nullif(a.resol_pia_12m, 0) as espera_implicita_total_dias,
    m.poblacion_65
from ancho a
join {{ ref('dependencia_mensual') }} m on m.fecha = a.fecha and m.cod = a.cod
where a.dias_solicitud_pia is not null or a.pia_sin_efectividad is not null
order by a.fecha, a.cod
