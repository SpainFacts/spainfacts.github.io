-- Minutos de trabajo que cuesta cada producto o servicio (elaboración propia, método en
-- docs/elaboracion-propia/costevida.md): precio en euros / (salario bruto por hora / 60).
--   Salario por hora: coste salarial total por hora efectiva de la ETCL del INE (tabla
--     6040, ambas jornadas, industria, construcción y servicios), media de los cuatro
--     trimestres; solo años completos.
--   Precios: valor unitario de la EPF (INE 73844, 2016-2025) para alimentos, tabaco y la
--     cesta; Boletín Petrolero de la Comisión Europea para la gasolina (media anual);
--     Eurostat nrg_pc_204 para la luz (media de los dos semestres, hogar de 2.500-5.000
--     kWh al año, con impuestos) por 250 kWh al mes; mediana del alquiler mensual de los
--     pisos (vivienda colectiva) de la Estadística de Vivienda en Alquiler del INE
--     (mart vivienda_alquiler).
--   Cesta de la compra: cantidades medias que consume una persona en una semana (media
--     2016-2025 de la EPF de cada alimento y bebida no alcohólica) valoradas a los precios
--     de cada año. Las cantidades son fijas para que solo cambien los precios.
with salario as (
    select
        cast(year(fecha) as integer) as anio,
        avg(valor) as salario_hora_eur,
        count(*) as trimestres
    from {{ source('raw_costevida', 'costevida_etcl_salario_hora') }}
    where serie like 'Ambas jornadas. Industria, construcción y servicios%'
      and serie like '%Coste salarial total por hora%'
    group by 1
    having count(*) = 4
),

epf as (
    select anio, producto_epf, precio_eur, cantidad_persona, en_cesta
    from {{ ref('costevida_precios_euros') }}
),

cesta_cantidades as (
    -- cantidad semanal fija: media de los años con dato, entre 52 semanas
    select producto_epf, avg(cantidad_persona) / 52 as cantidad_semana
    from epf
    where en_cesta and cantidad_persona is not null
    group by producto_epf
    having count(*) = (select count(distinct anio) from epf)
),

precios as (
    select anio, 'Un litro de aceite de oliva' as concepto, 1 as orden, precio_eur, 'INE, EPF (valor unitario)' as fuente_precio
    from epf where producto_epf = 'Aceite de oliva'
    union all
    select anio, 'Una docena de huevos', 2, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Huevos'
    union all
    select anio, 'Un litro de leche semidesnatada', 3, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Leche desnatada y semidesnatada de origen animal'
    union all
    select anio, 'Un kilo de pan', 4, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Pan'
    union all
    select anio, 'Un kilo de pollo', 5, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Carne de ave'
    union all
    select anio, 'Un kilo de café', 6, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Café, no en cápsulas y sustitutivos del café'
    union all
    select anio, 'Una cajetilla de tabaco', 7, precio_eur, 'INE, EPF (valor unitario)'
    from epf where producto_epf = 'Cigarrillos'
    union all
    select e.anio, 'La compra de alimentos de una semana (una persona)', 8, sum(e.precio_eur * c.cantidad_semana),
        'INE, EPF (cantidades y valores unitarios)'
    from epf e join cesta_cantidades c using (producto_epf)
    group by e.anio
    having count(*) = (select count(*) from cesta_cantidades)
    union all
    select anio, 'Un depósito de gasolina (50 litros)', 9, 50 * avg(eur_litro), 'Comisión Europea, Boletín Petrolero'
    from {{ ref('mercado_energia_carburantes') }}
    where cod_pais = 'ES' and producto = 'Gasolina 95'
    group by anio
    having count(*) >= 45
    union all
    select anio, 'La factura de la luz de un mes (250 kWh)', 10, 250 * avg(eur_kwh), 'Eurostat (nrg_pc_204)'
    from {{ ref('mercado_energia_hogares') }}
    where cod_pais = 'ES' and energia = 'Electricidad'
    group by anio
    having count(*) = 2
    union all
    select anio, 'El alquiler de un piso, un mes (mediana)', 11, alquiler_mes_mediana, 'INE, Estadística de Vivienda en Alquiler'
    from {{ ref('vivienda_alquiler') }}
    where nivel = 'pais' and tipologia = 'Colectiva' and alquiler_mes_mediana is not null
)

select
    p.anio,
    p.concepto,
    p.orden,
    p.precio_eur,
    p.precio_eur * d.factor as precio_eur_real,
    d.anio_base,
    s.salario_hora_eur,
    p.precio_eur / (s.salario_hora_eur / 60) as minutos_trabajo,
    p.precio_eur / s.salario_hora_eur as horas_trabajo,
    p.fuente_precio
from precios p
join salario s on s.anio = p.anio
left join {{ ref('deflactor') }} d on d.anio = p.anio
