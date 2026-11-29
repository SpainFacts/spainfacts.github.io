{#
  Cálculo de la nómina (elaboración propia, método en docs/elaboracion-propia/nomina.md).

  Uso, dentro de un WITH:
      with casos as (select anio, cod_ccaa, salario_bruto_eur, contrato, ... from ...),
      {{ nomina_calculo('casos') }}
      select * from nomina_final

  `casos` necesita: anio, cod_ccaa (INE, régimen común), salario_bruto_eur (anual) y contrato
  ('indefinido' o 'temporal'); el resto de sus columnas pasa tal cual. Supuestos: declaración
  individual, solo rendimientos del trabajo de un pagador, menor de 65 años, sin hijos ni
  discapacidad, sin deducciones autonómicas; base de cotización = salario / 12 con el tope
  máximo (la base mínima no se aplica: por debajo, se entiende jornada parcial).
  Los casos deben ser únicos por (anio, cod_ccaa, contrato, salario_bruto_eur). Debe dar lo mismo que src/lib/components/CalculadoraNomina.svelte.
#}
{% macro nomina_calculo(casos) %}
nomina_p as (
    select anio, cod_ccaa, parametro, valor from {{ ref('nomina_irpf_parametros') }}
),

nomina_pe as (
    -- parámetros estatales (cod 00) de cada año, en columnas
    select
        anio,
        max(valor) filter (where parametro = 'ss_base_maxima_mes') as base_max_mes,
        max(valor) filter (where parametro = 'otros_gastos_trabajo') as otros_gastos,
        max(valor) filter (where parametro = 'red_trabajo_limite') as red_limite,
        max(valor) filter (where parametro = 'ded_smi_importe') as smi_importe,
        max(valor) filter (where parametro = 'ded_smi_desde') as smi_desde,
        max(valor) filter (where parametro = 'ded_smi_hasta') as smi_hasta,
        max(valor) filter (where parametro = 'ded_smi_pendiente') as smi_pendiente
    from nomina_p
    where cod_ccaa = '00'
    group by anio
),

nomina_red as (
    -- tramos de la reducción por rendimientos del trabajo (art. 20 Ley IRPF)
    select
        anio,
        cast(regexp_extract(parametro, 'red_trabajo_t(\d+)_', 1) as integer) as tramo,
        max(valor) filter (where parametro like '%\_desde' escape '\') as desde,
        max(valor) filter (where parametro like '%\_importe' escape '\') as importe,
        max(valor) filter (where parametro like '%\_pendiente' escape '\') as pendiente
    from nomina_p
    where cod_ccaa = '00' and regexp_matches(parametro, '^red_trabajo_t\d+_')
    group by 1, 2
),

nomina_minimo as (
    -- mínimo del contribuyente (menor de 65, sin hijos): estatal y de cada comunidad
    -- (si la comunidad no tiene uno propio, el estatal)
    select c.anio, c.cod_ccaa,
           max(e.valor) as minimo_estatal,
           coalesce(max(a.valor), max(e.valor)) as minimo_autonomico
    from (select distinct anio, cod_ccaa from {{ casos }}) c
    join nomina_p e on e.anio = c.anio and e.cod_ccaa = '00' and e.parametro = 'minimo_contribuyente'
    left join nomina_p a on a.anio = c.anio and a.cod_ccaa = c.cod_ccaa and a.parametro = 'minimo_contribuyente'
    group by 1, 2
),

nomina_tipos as (
    select anio, contrato,
           sum(tipo_empresa_pct) as emp_pct,
           sum(tipo_trabajador_pct) as trab_pct
    from (
        select t.anio, k.contrato, t.tipo_empresa_pct, t.tipo_trabajador_pct
        from {{ ref('nomina_cotizaciones') }} t
        cross join (values ('indefinido'), ('temporal')) as k(contrato)
        where t.concepto <> 'solidaridad' and t.contrato in ('todos', k.contrato)
    )
    group by 1, 2
),

nomina_c1 as (
    select
        c.*,
        pe.base_max_mes,
        least(c.salario_bruto_eur, 12 * pe.base_max_mes) as base_cotizacion_eur,
        t.emp_pct, t.trab_pct,
        pe.otros_gastos, pe.red_limite, pe.smi_importe, pe.smi_desde, pe.smi_hasta, pe.smi_pendiente,
        m.minimo_estatal, m.minimo_autonomico
    from {{ casos }} c
    join nomina_pe pe on pe.anio = c.anio
    join nomina_tipos t on t.anio = c.anio and t.contrato = c.contrato
    join nomina_minimo m on m.anio = c.anio and m.cod_ccaa = c.cod_ccaa
),

nomina_solid as (
    -- cotización adicional de solidaridad sobre la parte del salario por encima de la base máxima
    select
        c.anio, c.cod_ccaa, c.contrato, c.salario_bruto_eur,
        sum(greatest(0, least(c.salario_bruto_eur, coalesce(s.hasta_x_base_maxima, 1e9) * 12 * c.base_max_mes)
                       - s.desde_x_base_maxima * 12 * c.base_max_mes) * s.tipo_empresa_pct / 100) as solid_emp,
        sum(greatest(0, least(c.salario_bruto_eur, coalesce(s.hasta_x_base_maxima, 1e9) * 12 * c.base_max_mes)
                       - s.desde_x_base_maxima * 12 * c.base_max_mes) * s.tipo_trabajador_pct / 100) as solid_trab
    from (select distinct anio, cod_ccaa, contrato, salario_bruto_eur, base_max_mes from nomina_c1) c
    join {{ ref('nomina_cotizaciones') }} s on s.anio = c.anio and s.concepto = 'solidaridad'
    group by 1, 2, 3, 4
),

nomina_c2 as (
    select
        c.*,
        c.base_cotizacion_eur * c.emp_pct / 100 + coalesce(s.solid_emp, 0) as cotizacion_empresa_eur,
        c.base_cotizacion_eur * c.trab_pct / 100 + coalesce(s.solid_trab, 0) as cotizacion_trabajador_eur
    from nomina_c1 c
    left join nomina_solid s using (anio, cod_ccaa, contrato, salario_bruto_eur)
),

nomina_c3 as (
    -- rendimiento neto del trabajo, reducción del art. 20 y base liquidable
    select
        c.*,
        c.salario_bruto_eur - c.cotizacion_trabajador_eur as rendimiento_neto_previo_eur,
        case when c.salario_bruto_eur - c.cotizacion_trabajador_eur >= c.red_limite then 0
             else greatest(0, (
                 select r.importe - r.pendiente * ((c.salario_bruto_eur - c.cotizacion_trabajador_eur) - r.desde)
                 from nomina_red r
                 where r.anio = c.anio and r.desde <= c.salario_bruto_eur - c.cotizacion_trabajador_eur
                 order by r.desde desc limit 1))
        end as reduccion_trabajo_eur
    from nomina_c2 c
),

nomina_c4 as (
    select
        c.*,
        greatest(0, c.rendimiento_neto_previo_eur - c.otros_gastos - c.reduccion_trabajo_eur) as base_liquidable_eur
    from nomina_c3 c
),

nomina_escala as (
    select e.anio, e.cod_ccaa, e.base_desde_eur as desde,
           coalesce(lead(e.base_desde_eur) over (partition by e.anio, e.cod_ccaa order by e.tramo), 1e12) as hasta,
           e.tipo_pct
    from {{ ref('nomina_irpf_escalas') }} e
),

nomina_cuotas as (
    -- escala(base) - escala(mínimo), estatal y autonómica
    select
        c.anio, c.cod_ccaa, c.contrato, c.salario_bruto_eur,
        sum(case when e.cod_ccaa = '00' then
                (greatest(0, least(c.base_liquidable_eur, e.hasta) - e.desde)
                 - greatest(0, least(least(c.minimo_estatal, c.base_liquidable_eur), e.hasta) - e.desde)) * e.tipo_pct / 100
            else 0 end) as cuota_estatal_eur,
        sum(case when e.cod_ccaa = c.cod_ccaa then
                (greatest(0, least(c.base_liquidable_eur, e.hasta) - e.desde)
                 - greatest(0, least(least(c.minimo_autonomico, c.base_liquidable_eur), e.hasta) - e.desde)) * e.tipo_pct / 100
            else 0 end) as cuota_autonomica_eur
    from nomina_c4 c
    join nomina_escala e on e.anio = c.anio and e.cod_ccaa in ('00', c.cod_ccaa)
    group by 1, 2, 3, 4
),

nomina_resultado as (
    select
        c.* exclude (base_max_mes, emp_pct, trab_pct, otros_gastos, red_limite, smi_importe, smi_desde, smi_hasta,
                     smi_pendiente, minimo_estatal, minimo_autonomico),
        q.cuota_estatal_eur,
        q.cuota_autonomica_eur,
        -- deducción por rendimientos del trabajo de 2025 (DA 61.ª Ley IRPF), con el límite de la cuota
        least(q.cuota_estatal_eur + q.cuota_autonomica_eur,
              case when c.smi_importe is null or c.salario_bruto_eur >= c.smi_hasta then 0
                   when c.salario_bruto_eur < c.smi_desde then c.smi_importe
                   else c.smi_importe - c.smi_pendiente * (c.salario_bruto_eur - c.smi_desde) end) as deduccion_smi_eur
    from nomina_c4 c
    join nomina_cuotas q using (anio, cod_ccaa, contrato, salario_bruto_eur)
),

nomina_final as (
    select
        r.*,
        r.cuota_estatal_eur + r.cuota_autonomica_eur - r.deduccion_smi_eur as irpf_eur,
        r.salario_bruto_eur - r.cotizacion_trabajador_eur
            - (r.cuota_estatal_eur + r.cuota_autonomica_eur - r.deduccion_smi_eur) as salario_neto_eur,
        r.salario_bruto_eur + r.cotizacion_empresa_eur as coste_laboral_eur
    from nomina_resultado r
)
{% endmacro %}
