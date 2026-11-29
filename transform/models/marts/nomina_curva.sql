-- Elaboración propia: impuestos y cotizaciones de un asalariado según su salario bruto anual
-- (de 15.000 a 150.000 euros, de 1.000 en 1.000), por comunidad de régimen común y año de la
-- normativa (2022-2025). Supuestos: contrato indefinido, soltero, menor de 65 años, sin hijos,
-- solo rendimientos del trabajo, sin deducciones autonómicas (método en
-- docs/elaboracion-propia/nomina.md). Los salarios son importes nominales de cada año.
with ccaa as (
    select distinct anio, cod_ccaa from {{ ref('nomina_irpf_escalas') }} where cod_ccaa <> '00'
),

casos as (
    select c.anio, c.cod_ccaa, cast(s.salario as double) as salario_bruto_eur, 'indefinido' as contrato
    from ccaa c
    cross join range(15000, 150001, 1000) as s(salario)
),

{{ nomina_calculo('casos') }}

select
    f.anio,
    f.cod_ccaa,
    t.nombre as ccaa,
    f.salario_bruto_eur,
    round(f.coste_laboral_eur, 2) as coste_laboral_eur,
    round(f.cotizacion_empresa_eur, 2) as cotizacion_empresa_eur,
    round(f.cotizacion_trabajador_eur, 2) as cotizacion_trabajador_eur,
    round(f.base_liquidable_eur, 2) as base_liquidable_eur,
    round(f.cuota_estatal_eur, 2) as irpf_estatal_eur,
    round(f.cuota_autonomica_eur, 2) as irpf_autonomico_eur,
    round(f.deduccion_smi_eur, 2) as deduccion_smi_eur,
    round(f.irpf_eur, 2) as irpf_eur,
    round(f.salario_neto_eur, 2) as salario_neto_eur,
    round(100 * f.irpf_eur / f.salario_bruto_eur, 2) as tipo_irpf_pct,
    round(100 * (f.irpf_eur + f.cotizacion_trabajador_eur) / f.salario_bruto_eur, 2) as tipo_efectivo_pct,
    round(100 * (f.coste_laboral_eur - f.salario_neto_eur) / f.coste_laboral_eur, 2) as cuna_fiscal_pct
from nomina_final f
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = f.cod_ccaa
