-- Elaboración propia: ¿cuántos años hace que cada país gastaba en I+D lo que España gasta hoy?
-- Con el último año con dato de España (Eurostat rd_e_gerdfund, gasto total en % del PIB):
--   pct_pib               gasto del país ese mismo año
--   anio_nivel_espana     primer año en que el país gastó al menos lo que gasta hoy España
--   anios_ventaja         anio - anio_nivel_espana (NULL si el país gasta menos que España)
--   ventaja_minima        TRUE si el país ya superaba ese nivel en su primer año con dato: la
--                         ventaja real es mayor que la que se puede medir
--   primer_anio_dato      primer año de la serie del país
-- Todos los países con dato ese año.
with s as (
    select anio, cod_pais, pais, es_ue, gasto_pct_pib
    from {{ ref('ciencia_financiacion_paises') }}
    where origen = 'Total' and gasto_pct_pib is not null
),

ref as (
    select max(anio) as anio from s where cod_pais = 'ES'
),

nivel as (
    select s.gasto_pct_pib as nivel_es from s, ref where s.cod_pais = 'ES' and s.anio = ref.anio
),

actual as (
    select s.* from s, ref where s.anio = ref.anio
),

alcanza as (
    select s.cod_pais, min(s.anio) filter (where s.gasto_pct_pib >= n.nivel_es) as anio_nivel_espana,
           min(s.anio) as primer_anio_dato
    from s, nivel n
    group by 1
)

select
    a.anio,
    a.cod_pais,
    a.pais,
    a.es_ue,
    a.gasto_pct_pib as pct_pib,
    n.nivel_es as espana_pct_pib,
    case when a.cod_pais = 'ES' or a.gasto_pct_pib < n.nivel_es then null else l.anio_nivel_espana end
        as anio_nivel_espana,
    case when a.cod_pais = 'ES' or a.gasto_pct_pib < n.nivel_es then null else a.anio - l.anio_nivel_espana end
        as anios_ventaja,
    coalesce(a.cod_pais <> 'ES' and a.gasto_pct_pib >= n.nivel_es and l.anio_nivel_espana = l.primer_anio_dato, false)
        as ventaja_minima,
    l.primer_anio_dato
from actual a
cross join nivel n
join alcanza l on l.cod_pais = a.cod_pais
