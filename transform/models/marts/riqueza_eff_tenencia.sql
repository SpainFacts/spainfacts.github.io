-- Porcentaje de hogares que poseen cada activo o tienen cada tipo de deuda, por oleada de
-- la EFF (Banco de España). Fila «Todos los hogares» de los cuadros 3 (activos reales),
-- 5 (activos financieros) y 7 (deudas) del artículo de resultados más reciente que trae
-- la oleada. La oleada de 2008 no está: su artículo no se ha podido descargar.
with crudo as (
    select cast(oleada as integer) as anio, tipo, activo, hogares_pct, cast(anio_euros as integer) as anio_euros
    from {{ source('raw_riqueza', 'riqueza_eff_tenencia') }}
),

ultimo as (
    select anio, tipo, activo, max(anio_euros) as anio_euros
    from crudo
    group by all
),

nombres (activo, nombre, orden) as (
    values
        ('vivienda_principal', 'Vivienda principal', 1),
        ('otras_propiedades', 'Otras propiedades inmobiliarias', 2),
        ('negocios', 'Negocios por trabajo por cuenta propia', 3),
        ('joyas_arte', 'Joyas, obras de arte y antigüedades', 4),
        ('algun_activo_real', 'Algún activo real', 5),
        ('algun_activo', 'Algún activo (real o financiero)', 6),
        ('cuentas_pagos', 'Cuentas y depósitos para pagos', 11),
        ('cuentas_no_pagos', 'Cuentas no utilizables para pagos y cuentas vivienda', 12),
        ('acciones_cotizadas', 'Acciones cotizadas en bolsa', 13),
        ('fondos_inversion', 'Fondos de inversión', 14),
        ('renta_fija', 'Valores de renta fija', 15),
        ('pensiones_seguros', 'Planes de pensiones y seguros de vida de inversión', 16),
        ('acciones_no_cotizadas', 'Acciones no cotizadas y participaciones', 17),
        ('otros_financieros', 'Otros activos financieros', 18),
        ('algun_activo_financiero', 'Algún activo financiero', 19),
        ('alguna_deuda', 'Alguna deuda', 21),
        ('vivienda_principal_deuda', 'Deuda por la compra de la vivienda principal', 22),
        ('otras_propiedades_deuda', 'Deuda por la compra de otras propiedades', 23),
        ('credito_personal', 'Crédito personal', 24)
)

select
    c.anio,
    case c.tipo when 'real' then 'Activo real' when 'financiero' then 'Activo financiero' else 'Deuda' end as tipo,
    case when c.tipo = 'deuda' and c.activo in ('vivienda_principal', 'otras_propiedades')
         then c.activo || '_deuda' else c.activo end as activo_id,
    n.nombre as activo,
    n.orden,
    c.hogares_pct
from crudo c
join ultimo u using (anio, tipo, activo, anio_euros)
join nombres n
  on n.activo = case when c.tipo = 'deuda' and c.activo in ('vivienda_principal', 'otras_propiedades')
                     then c.activo || '_deuda' else c.activo end
order by c.anio, n.orden
