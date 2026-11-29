-- Créditos presupuestarios de I+D+I del Estado (cod_ccaa '00') y de las comunidades (Ministerio de
-- Ciencia, SICTI) con los grupos y las partidas normalizados:
--   grupo:        Total I+D+I | Política de gasto 46 | Otras políticas | Fondos generales universitarios
--   partida:      Total | Operaciones no financieras | Operaciones financieras | Cap. 1 ... Cap. 9
--   tipo_partida: total | operaciones | capitulo
with todo as (
    select '00' as cod_ccaa, grupo, partida, anio, provisional, creditos_iniciales_meur,
           creditos_definitivos_meur, obligaciones_meur
    from {{ source('raw_ciencia', 'ciencia_presupuesto_age') }}
    union all
    select cod_ccaa, grupo, partida, anio, provisional, creditos_iniciales_meur,
           creditos_definitivos_meur, obligaciones_meur
    from {{ source('raw_ciencia', 'ciencia_presupuesto_ccaa') }}
),

limpio as (
    select
        cod_ccaa,
        case
            when upper(grupo) like '%GASTOS I+D+I%' then 'Total I+D+I'
            when grupo like '%46%' then 'Política de gasto 46'
            when upper(grupo) like '%OTRA%' or upper(grupo) like '%OTROS%' then 'Otras políticas'
            when upper(grupo) like '%FGU%' or upper(grupo) like '%UNIVERSITARIOS%' then 'Fondos generales universitarios'
        end as grupo,
        trim(partida) as partida_original,
        cast(anio as integer) as anio,
        cast(provisional as boolean) as es_provisional,
        creditos_iniciales_meur,
        creditos_definitivos_meur,
        obligaciones_meur
    from todo
)

select
    cod_ccaa,
    grupo,
    case
        when partida_original = 'Total' then 'Total'
        when upper(partida_original) like '%NO FINANCIERAS%' then 'Operaciones no financieras'
        when upper(partida_original) like '%OPERACIONES FINANCIERAS%' then 'Operaciones financieras'
        when partida_original like '1.%' then 'Cap. 1 Gastos de personal'
        when partida_original like '2.%' then 'Cap. 2 Bienes y servicios'
        when partida_original like '3.%' then 'Cap. 3 Gastos financieros'
        when partida_original like '4.%' then 'Cap. 4 Transferencias corrientes'
        when partida_original like '6.%' then 'Cap. 6 Inversiones reales'
        when partida_original like '7.%' then 'Cap. 7 Transferencias de capital'
        when partida_original like '8.%' then 'Cap. 8 Activos financieros (préstamos)'
        when partida_original like '9.%' then 'Cap. 9 Pasivos financieros'
    end as partida,
    case
        when partida_original = 'Total' then 'total'
        when upper(partida_original) like '%OPERACIONES%' then 'operaciones'
        else 'capitulo'
    end as tipo_partida,
    anio,
    es_provisional,
    creditos_iniciales_meur,
    creditos_definitivos_meur,
    obligaciones_meur
from limpio
