-- Sistema de dependencia (SAAD) mes a mes por España y comunidad autónoma (IMSERSO).
-- Situación a fin de mes; fecha = primer día del mes.
--   pendientes_valoracion = solicitudes - resoluciones de grado (solicitudes en vigor
--     todavía sin valorar);
--   lista_espera = personas con derecho - personas con prestación (desde 2023 «con
--     resolución de PIA»): definición del IMSERSO;
--   limbo = pendientes_valoracion + lista_espera (elaboración propia, ver
--     docs/elaboracion-propia/dependencia.md).
-- Tasas por 1.000 personas de 65 y más del padrón del INE del mismo año (el último
-- disponible para los meses posteriores). Las personas atendidas incluyen menores de 65:
-- la tasa compara el sistema con la población mayor, no es la cobertura de los mayores.
-- Ceuta y Melilla se publicaban juntas hasta 2022: esos meses quedan fuera del detalle
-- por comunidad (España sí las incluye).
with largo as (
    select
        cast(fecha as date) as fecha,
        cod,
        variable,
        max(valor) as valor
    from {{ source('raw_dependencia', 'dependencia_saad') }}
    where cod <> '18+19'
    group by 1, 2, 3
),

ancho as (
    select
        fecha,
        cod,
        max(valor) filter (where variable = 'solicitudes') as solicitudes,
        max(valor) filter (where variable = 'resoluciones_grado') as resoluciones_grado,
        max(valor) filter (where variable = 'con_derecho') as con_derecho,
        max(valor) filter (where variable = 'con_prestacion') as con_prestacion,
        max(valor) filter (where variable = 'prestaciones') as prestaciones,
        max(valor) filter (where variable = 'prest_papd') as prest_prevencion,
        max(valor) filter (where variable = 'prest_teleasistencia') as prest_teleasistencia,
        max(valor) filter (where variable = 'prest_ayuda_domicilio') as prest_ayuda_domicilio,
        max(valor) filter (where variable = 'prest_centros_dia') as prest_centros_dia,
        max(valor) filter (where variable = 'prest_residencial') as prest_residencial,
        max(valor) filter (where variable = 'prest_pe_vinculada') as prest_pe_vinculada,
        max(valor) filter (where variable = 'prest_pe_cuidados_familiares') as prest_pe_cuidados_familiares,
        max(valor) filter (where variable = 'prest_pe_asistencia_personal') as prest_pe_asistencia_personal
    from largo
    group by 1, 2
),

poblacion as (
    select
        case when nivel = 'pais' then '00' else cod end as cod,
        anio,
        mayores_65,
        mayores_80
    from {{ ref('demografia_envejecimiento') }}
    where nivel in ('pais', 'ccaa')
),

con_poblacion as (
    select
        a.*,
        p.anio as anio_poblacion,
        p.mayores_65,
        p.mayores_80
    from ancho a
    asof left join poblacion p
        on p.cod = a.cod and p.anio <= year(a.fecha)
),

final as (
    select
        c.fecha,
        cast(year(c.fecha) as integer) as anio,
        cast(month(c.fecha) as integer) as mes,
        case when c.cod = '00' then 'pais' else 'ccaa' end as nivel,
        c.cod,
        t.nombre,
        cast(c.solicitudes as bigint) as solicitudes,
        cast(c.resoluciones_grado as bigint) as resoluciones_grado,
        cast(c.con_derecho as bigint) as con_derecho,
        cast(c.con_prestacion as bigint) as con_prestacion,
        cast(c.solicitudes - c.resoluciones_grado as bigint) as pendientes_valoracion,
        cast(c.con_derecho - c.con_prestacion as bigint) as lista_espera,
        cast((c.solicitudes - c.resoluciones_grado) + (c.con_derecho - c.con_prestacion) as bigint) as limbo,
        cast(c.prestaciones as bigint) as prestaciones,
        cast(c.prest_prevencion as bigint) as prest_prevencion,
        cast(c.prest_teleasistencia as bigint) as prest_teleasistencia,
        cast(c.prest_ayuda_domicilio as bigint) as prest_ayuda_domicilio,
        cast(c.prest_centros_dia as bigint) as prest_centros_dia,
        cast(c.prest_residencial as bigint) as prest_residencial,
        cast(c.prest_pe_vinculada as bigint) as prest_pe_vinculada,
        cast(c.prest_pe_cuidados_familiares as bigint) as prest_pe_cuidados_familiares,
        cast(c.prest_pe_asistencia_personal as bigint) as prest_pe_asistencia_personal,
        100.0 * c.prest_pe_cuidados_familiares / nullif(c.prestaciones, 0) as cuidados_familiares_pct,
        100.0 * (c.con_derecho - c.con_prestacion) / nullif(c.con_derecho, 0) as lista_espera_pct,
        cast(c.mayores_65 as bigint) as poblacion_65,
        cast(c.mayores_80 as bigint) as poblacion_80,
        c.anio_poblacion,
        1000.0 * c.solicitudes / nullif(c.mayores_65, 0) as solicitudes_por_1000_mayores,
        1000.0 * c.con_derecho / nullif(c.mayores_65, 0) as con_derecho_por_1000_mayores,
        1000.0 * c.con_prestacion / nullif(c.mayores_65, 0) as con_prestacion_por_1000_mayores,
        1000.0 * (c.con_derecho - c.con_prestacion) / nullif(c.mayores_65, 0) as lista_espera_por_1000_mayores,
        1000.0 * ((c.solicitudes - c.resoluciones_grado) + (c.con_derecho - c.con_prestacion))
            / nullif(c.mayores_65, 0) as limbo_por_1000_mayores,
        1000.0 * c.prest_residencial / nullif(c.mayores_65, 0) as prest_residencial_por_1000_mayores,
        1000.0 * c.con_prestacion / nullif(c.mayores_80, 0) as con_prestacion_por_1000_mayores_80
    from con_poblacion c
    join {{ ref('territorios') }} t
        on t.cod = c.cod and t.nivel = case when c.cod = '00' then 'pais' else 'ccaa' end
    where c.solicitudes is not null
)

select * from final
order by fecha, cod
