-- El Gobierno de Sánchez en cifras: datos recientes de indicadores que no salen tal cual de una
-- tabla publicada, sino de cruzar dos (seed sanchez_subanual, tabla = stg_sanchez_cruces).
-- Columnas: clave (indicador), desde (primer día de la ventana), fecha (primer día del último
-- mes o trimestre de la ventana) y valor (bruto, antes de dividir por la población).
--
--  * cp_deuda_pib (trimestral): deuda de las administraciones públicas según el Protocolo de
--    Déficit Excesivo (Banco de España, deuda_mensual, último mes del trimestre) sobre el PIB
--    nominal de los cuatro últimos trimestres (INE, economia_pib_trimestral). Es el mismo cálculo
--    que hace el Banco de España para la ratio trimestral; con el año completo coincide con la
--    ratio anual de Eurostat (100,5 % en 2025).
--  * seg_infracciones y seg_homicidios (doce meses): infracciones penales conocidas y homicidios
--    dolosos y asesinatos consumados (Ministerio del Interior). Una fila por año completo
--    (crimen_serie_larga) y, para el último Balance de Criminalidad publicado (crimen_ultimo_periodo,
--    acumulado de enero al último trimestre), la ventana de los doce meses que acaba en ese
--    trimestre: año anterior completo + acumulado de este año − mismo acumulado del año anterior.
with pib as (
    select
        trimestre as fecha,
        sum(nominal_meur) over (order by trimestre rows between 3 preceding and current row) as pib_4t,
        count(nominal_meur) over (order by trimestre rows between 3 preceding and current row) as n
    from {{ ref('economia_pib_trimestral') }}
    where componente = 'B1GQ'
),

deuda as (
    select cast(date_trunc('quarter', fecha) as date) as fecha, deuda_meur
    from {{ ref('deuda_mensual') }}
    where sector = 'Total AAPP' and month(fecha) in (3, 6, 9, 12)
),

deuda_pib as (
    select
        'cp_deuda_pib' as clave,
        d.fecha as desde,
        d.fecha,
        100.0 * d.deuda_meur / p.pib_4t as valor
    from deuda d
    join pib p using (fecha)
    where p.n = 4
),

crimen_anual as (
    select
        case when codigo_tipologia = '1.1.1' then 'seg_homicidios' else 'seg_infracciones' end as clave,
        cast(anio as integer) as anio,
        sum(infracciones) as infracciones
    from {{ ref('crimen_serie_larga') }}
    where nivel = 'pais'
      and (tipologia = 'TOTAL INFRACCIONES PENALES' or codigo_tipologia = '1.1.1')
    group by 1, 2
),

crimen_parcial as (
    select
        case when categoria = 'Homicidios y asesinatos consumados' then 'seg_homicidios' else 'seg_infracciones' end as clave,
        cast(anio as integer) as anio,
        case periodo
            when 'enero-marzo' then 3
            when 'enero-junio' then 6
            when 'enero-septiembre' then 9
        end as meses,
        infracciones,
        infracciones_anio_anterior
    from {{ ref('crimen_ultimo_periodo') }}
    where nivel = 'pais'
      and categoria in ('Total infracciones penales', 'Homicidios y asesinatos consumados')
),

crimen as (
    select clave, make_date(anio, 1, 1) as desde, make_date(anio, 12, 1) as fecha, infracciones as valor
    from crimen_anual
    union all
    select
        p.clave,
        make_date(p.anio - 1, p.meses + 1, 1) as desde,
        make_date(p.anio, p.meses, 1) as fecha,
        a.infracciones + p.infracciones - p.infracciones_anio_anterior as valor
    from crimen_parcial p
    join crimen_anual a on a.clave = p.clave and a.anio = p.anio - 1
    where p.meses is not null
      and not exists (select 1 from crimen_anual x where x.clave = p.clave and x.anio = p.anio)
)

select clave, desde, fecha, valor from deuda_pib
union all
select clave, desde, fecha, valor from crimen
