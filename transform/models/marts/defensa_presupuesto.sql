-- Presupuesto del Ministerio de Defensa (Sección 14 del Presupuesto del Estado): lo aprobado
-- frente a lo gastado, año a año desde 2008 (elaboración propia con los datos de cierre de la
-- IGAE publicados en el BOE; faltan 2017 y 2020, cuyos PDF son imagen).
--   credito_inicial: lo que aprobaron las Cortes (o el presupuesto prorrogado);
--   modificaciones: lo añadido o quitado durante el año, por tipo (ampliaciones de crédito,
--     sobre todo para las operaciones en el exterior; créditos extraordinarios y suplementos,
--     con los que se han pagado los programas especiales de modernización; transferencias
--     netas entre secciones; incorporaciones de remanentes; créditos generados por ingresos;
--     bajas por anulación);
--   obligaciones: gasto reconocido en el año (lo realmente gastado);
--   desviacion = obligaciones - crédito inicial; desviacion_pct en % del crédito inicial;
--   gasto_otan_meur: lo que España declara a la OTAN ese año (Tabla 1); otros_gastos_otan_meur
--     = gasto OTAN - obligaciones de la Sección 14: el gasto en defensa que está fuera del
--     presupuesto del Ministerio (pensiones militares de Clases Pasivas, programas de armamento
--     prefinanciados por Industria, organismos autónomos de Defensa y otros gastos que el
--     Gobierno incluye en su declaración a la OTAN).
-- Euros constantes con el IPC (ref deflactor) y por habitante con el padrón del INE.
with p as (
    select
        cast(anio as integer) as anio,
        upper(seccion) like '%TOTAL%' as es_total,
        estado,
        max(credito_inicial_miles_eur) as credito_inicial,
        max(modificaciones_miles_eur) as modificaciones,
        max(credito_definitivo_miles_eur) as credito_definitivo,
        max(obligaciones_miles_eur) as obligaciones,
        max(pagos_miles_eur) as pagos,
        max(remanentes_miles_eur) as remanentes,
        max(creditos_extraordinarios_miles_eur) as creditos_extraordinarios,
        max(suplementos_miles_eur) as suplementos,
        max(ampliaciones_miles_eur) as ampliaciones,
        max(transferencias_positivas_miles_eur) as transferencias_positivas,
        max(transferencias_negativas_miles_eur) as transferencias_negativas,
        max(incorporaciones_miles_eur) as incorporaciones,
        max(generados_ingresos_miles_eur) as generados_ingresos,
        max(bajas_anulacion_miles_eur) as bajas_anulacion,
        max(otras_miles_eur) as otras
    from {{ source('raw_defensa', 'defensa_presupuesto_estado') }}
    -- 2016 rotula la sección «MINISTERIO DE DEFENSA»
    where upper(seccion) in ('DEFENSA', 'MINISTERIO DE DEFENSA') or upper(seccion) like 'TOTAL%'
    group by 1, 2, 3
),

def as (
    select
        e.anio,
        e.credito_inicial / 1e3 as credito_inicial_meur,
        e.modificaciones / 1e3 as modificaciones_meur,
        e.credito_definitivo / 1e3 as credito_definitivo_meur,
        e.obligaciones / 1e3 as obligaciones_meur,
        e.pagos / 1e3 as pagos_meur,
        e.remanentes / 1e3 as remanentes_meur,
        m.ampliaciones / 1e3 as ampliaciones_meur,
        (m.creditos_extraordinarios + m.suplementos) / 1e3 as extraordinarios_suplementos_meur,
        (m.transferencias_positivas + m.transferencias_negativas) / 1e3 as transferencias_netas_meur,
        m.incorporaciones / 1e3 as incorporaciones_meur,
        m.generados_ingresos / 1e3 as generados_ingresos_meur,
        (m.bajas_anulacion + coalesce(m.otras, 0)) / 1e3 as bajas_otras_meur,
        t.obligaciones / 1e3 as obligaciones_estado_meur
    from p e
    left join p m on m.anio = e.anio and not m.es_total and m.estado = 'modificaciones'
    left join p t on t.anio = e.anio and t.es_total and t.estado = 'ejecucion'
    where not e.es_total and e.estado = 'ejecucion'
),

otan as (
    select cast(anio as integer) as anio, max(valor) as gasto_otan_meur
    from {{ source('raw_defensa', 'defensa_otan') }}
    where pais_otan = 'Spain' and hoja = 'Table 1' and bloque like '%Current prices%'
    group by 1
),

pob as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    d.anio,
    d.credito_inicial_meur,
    d.modificaciones_meur,
    d.credito_definitivo_meur,
    d.obligaciones_meur,
    d.pagos_meur,
    d.remanentes_meur,
    d.obligaciones_meur - d.credito_inicial_meur as desviacion_meur,
    100 * (d.obligaciones_meur / d.credito_inicial_meur - 1) as desviacion_pct,
    d.ampliaciones_meur,
    d.extraordinarios_suplementos_meur,
    d.transferencias_netas_meur,
    d.incorporaciones_meur,
    d.generados_ingresos_meur,
    d.bajas_otras_meur,
    100 * d.obligaciones_meur / d.obligaciones_estado_meur as pct_gasto_estado,
    d.credito_inicial_meur * f.factor as credito_inicial_meur_real,
    d.obligaciones_meur * f.factor as obligaciones_meur_real,
    (d.obligaciones_meur - d.credito_inicial_meur) * f.factor as desviacion_meur_real,
    d.credito_inicial_meur * 1e6 / pb.poblacion * f.factor as credito_inicial_eur_hab_real,
    d.obligaciones_meur * 1e6 / pb.poblacion * f.factor as obligaciones_eur_hab_real,
    o.gasto_otan_meur,
    o.gasto_otan_meur * f.factor as gasto_otan_meur_real,
    o.gasto_otan_meur - d.obligaciones_meur as otros_gastos_otan_meur,
    (o.gasto_otan_meur - d.obligaciones_meur) * f.factor as otros_gastos_otan_meur_real,
    pb.poblacion,
    f.anio_base
from def d
left join {{ ref('deflactor') }} f on f.anio = d.anio
left join pob pb on pb.anio = d.anio
left join otan o on o.anio = d.anio
order by d.anio
