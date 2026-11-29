-- Elaboración propia: cómo ha cambiado lo que se queda un mismo salario real con la normativa
-- de cada año (2022-2025). Los tres salarios tipo (percentil 25, mediana y percentil 90 del
-- último año de la Encuesta Anual de Estructura Salarial) se pasan a euros del año base del
-- deflactor y, para cada año, a euros de ese año (real / factor del IPC); se calcula la nómina
-- con la normativa de ese año y el neto se vuelve a pasar a euros constantes. Así, si el neto
-- real cambia, es por los impuestos y cotizaciones (incluida la «progresividad en frío» de
-- tramos no actualizados con la inflación), no por el salario. Mismos supuestos que
-- nomina_curva.
with eaes as (
    select e.anio as anio_salario, e.percentil_25_eur, e.mediana_eur, e.percentil_90_eur, d.factor
    from {{ ref('nomina_salarios_distribucion') }} e
    join {{ ref('deflactor') }} d on d.anio = e.anio
    where e.cod = '00' and e.sexo = 'Ambos sexos'
      and e.anio = (select max(anio) from {{ ref('nomina_salarios_distribucion') }})
),

tipos as (
    select anio_salario, 'Percentil 25' as salario_tipo, 1 as orden, percentil_25_eur * factor as salario_real from eaes
    union all
    select anio_salario, 'Mediana', 2, mediana_eur * factor from eaes
    union all
    select anio_salario, 'Percentil 90', 3, percentil_90_eur * factor from eaes
),

casos as (
    select c.anio, c.cod_ccaa, round(t.salario_real / d.factor, 2) as salario_bruto_eur, 'indefinido' as contrato,
           t.salario_tipo, t.orden, t.anio_salario, t.salario_real, d.factor, d.anio_base
    from (select distinct anio, cod_ccaa from {{ ref('nomina_irpf_escalas') }} where cod_ccaa <> '00') c
    join {{ ref('deflactor') }} d on d.anio = c.anio
    cross join tipos t
),

{{ nomina_calculo('casos') }}

select
    f.anio,
    f.cod_ccaa,
    t.nombre as ccaa,
    f.salario_tipo,
    f.orden,
    f.anio_salario,
    f.salario_bruto_eur,
    round(f.salario_real, 2) as salario_bruto_eur_real,
    round(f.salario_neto_eur, 2) as salario_neto_eur,
    round(f.salario_neto_eur * f.factor, 2) as salario_neto_eur_real,
    round(f.irpf_eur * f.factor, 2) as irpf_eur_real,
    round(f.cotizacion_trabajador_eur * f.factor, 2) as cotizacion_trabajador_eur_real,
    round(100 * (f.irpf_eur + f.cotizacion_trabajador_eur) / f.salario_bruto_eur, 2) as tipo_efectivo_pct,
    round(100 * (f.coste_laboral_eur - f.salario_neto_eur) / f.coste_laboral_eur, 2) as cuna_fiscal_pct,
    f.anio_base
from nomina_final f
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = f.cod_ccaa
