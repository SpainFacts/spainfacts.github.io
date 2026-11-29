-- Elaboración propia: salario neto, impuestos y cotizaciones de tres salarios tipo en cada
-- comunidad de régimen común con la normativa del último año del seed (2025). Los salarios
-- tipo son el percentil 25, la mediana y el percentil 90 del salario bruto anual de España en
-- el último año de la Encuesta Anual de Estructura Salarial del INE. Mismos supuestos que
-- nomina_curva (indefinido, soltero, menor de 65 años, sin hijos ni deducciones autonómicas).
with normativa as (
    select max(anio) as anio from {{ ref('nomina_irpf_escalas') }}
),

eaes as (
    select anio as anio_salario, percentil_25_eur, mediana_eur, percentil_90_eur
    from {{ ref('nomina_salarios_distribucion') }}
    where cod = '00' and sexo = 'Ambos sexos'
      and anio = (select max(anio) from {{ ref('nomina_salarios_distribucion') }})
),

tipos as (
    select anio_salario, 'Percentil 25' as salario_tipo, 1 as orden, percentil_25_eur as salario from eaes
    union all
    select anio_salario, 'Mediana', 2, mediana_eur from eaes
    union all
    select anio_salario, 'Percentil 90', 3, percentil_90_eur from eaes
),

casos as (
    select n.anio, c.cod_ccaa, t.salario as salario_bruto_eur, 'indefinido' as contrato,
           t.salario_tipo, t.orden, t.anio_salario
    from normativa n
    cross join tipos t
    join (select distinct anio, cod_ccaa from {{ ref('nomina_irpf_escalas') }} where cod_ccaa <> '00') c
      on c.anio = n.anio
),

{{ nomina_calculo('casos') }}

select
    f.anio,
    f.anio_salario,
    f.salario_tipo,
    f.orden,
    f.cod_ccaa,
    t.nombre as ccaa,
    f.salario_bruto_eur,
    round(f.coste_laboral_eur, 2) as coste_laboral_eur,
    round(f.cotizacion_trabajador_eur, 2) as cotizacion_trabajador_eur,
    round(f.irpf_eur, 2) as irpf_eur,
    round(f.salario_neto_eur, 2) as salario_neto_eur,
    round(f.salario_neto_eur - avg(f.salario_neto_eur) over (partition by f.salario_tipo), 2)
        as diferencia_neto_media_ccaa_eur,
    round(100 * f.irpf_eur / f.salario_bruto_eur, 2) as tipo_irpf_pct,
    round(100 * (f.coste_laboral_eur - f.salario_neto_eur) / f.coste_laboral_eur, 2) as cuna_fiscal_pct
from nomina_final f
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = f.cod_ccaa
