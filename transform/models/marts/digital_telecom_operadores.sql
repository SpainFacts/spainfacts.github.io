-- Líneas de banda ancha fija (minorista) y de telefonía móvil por operador, mes a mes, y su
-- cuota de mercado; portabilidades móviles ganadas y perdidas por operador (CNMC, datos
-- mensuales). Móvil: sin las líneas de máquinas (M2M), que la CNMC no reparte por operador.
-- MASORANGE (abril 2024 - agosto 2026) y «Orange España» (desde septiembre 2026) son el mismo
-- operador fusionado: se rotulan «MasOrange». Orange y Grupo MÁSMÓVIL van separados hasta marzo de 2024.
with r as (
    select
        cast(mes || '-01' as date) as fecha,
        case servicio when 'Banda ancha fija minorista' then 'Banda ancha fija' else servicio end as servicio,
        concepto,
        case
            when operador in ('MASORANGE', 'Orange España') then 'MasOrange'
            when operador = 'Grupo MASMOVIL' then 'Grupo MÁSMÓVIL'
            when operador = 'OMV' then 'Operadores móviles virtuales'
            else operador
        end as operador,
        tipo_portabilidad,
        lineas,
        portabilidades
    from {{ source('raw_digital', 'digital_cnmc_mensual') }}
    where servicio in ('Banda ancha fija minorista', 'Telefonía móvil')
      and operador <> 'N/A'
),

lineas as (
    select fecha, servicio, operador, sum(lineas) as lineas
    from r where concepto = 'Líneas' and lineas is not null
    group by fecha, servicio, operador
),

port as (
    select fecha, servicio, operador,
        sum(portabilidades) filter (where tipo_portabilidad = 'Importados') as entrada,
        sum(portabilidades) filter (where tipo_portabilidad = 'Exportados') as salida
    from r where concepto = 'Portabilidades'
    group by fecha, servicio, operador
)

select
    l.fecha,
    cast(year(l.fecha) as integer) as anio,
    l.servicio,
    l.operador,
    cast(l.lineas as bigint) as lineas,
    round(100.0 * l.lineas / sum(l.lineas) over (partition by l.fecha, l.servicio), 2) as cuota_pct,
    cast(p.entrada as bigint) as portabilidades_entrada,
    cast(p.salida as bigint) as portabilidades_salida,
    cast(p.entrada - p.salida as bigint) as portabilidades_saldo
from lineas l
left join port p on p.fecha = l.fecha and p.servicio = l.servicio and p.operador = l.operador
