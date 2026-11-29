-- Atención primaria por comunidad autónoma y año (y España, cod_ccaa '00'): profesionales,
-- consultas, urgencias y opinión de los pacientes. Fuente: Ministerio de Sanidad,
-- Indicadores Clave del SNS (INCLASNS), que a su vez toma los datos del Sistema de
-- Información de Atención Primaria (SIAP), de la estadística de centros con internamiento
-- (urgencias hospitalarias) y del Barómetro Sanitario (CIS).
--   medicos_ap_por_1000_asig     médicos de familia y pediatras de AP por 1.000 personas con
--                                tarjeta sanitaria asignada (31-dic)
--   enfermeras_ap_por_1000_asig  enfermeras de AP por 1.000 personas asignadas
--   consultas_medicina_por_hab   consultas de medicina de AP por persona asignada y año
--                                (centro y domicilio, horario ordinario)
--   consultas_enfermeria_por_hab lo mismo en enfermería
--   urgencias_ap_por_1000_hab    urgencias atendidas por la AP (turnos de urgencia y
--                                atención continuada) por 1.000 personas asignadas
--   urgencias_hosp_por_1000_hab  urgencias hospitalarias por 1.000 habitantes
--   cita_24_48h_pct              % de quienes pidieron cita con el médico de familia que la
--                                consiguió el mismo día o al siguiente (Barómetro, 18+ años)
--   valoracion_ap_pct / _ae_pct  % que valora como buena o muy buena la atención del
--                                médico de familia / del especialista (Barómetro)
--   satisfaccion_sistema         satisfacción con el funcionamiento de la sanidad pública,
--                                media de 1 a 10 (Barómetro)
-- Elaboración propia (docs/elaboracion-propia/primaria.md):
--   consultas_por_medico_dia     presión asistencial = consultas por persona asignada /
--                                médicos por persona asignada / días laborables del año
--                                (lunes a viernes menos 14 festivos).
-- Se descarta un año de un indicador si repite exactamente el valor del año anterior en
-- todas las comunidades (INCLASNS arrastra así el último dato: médicos de AP en 2025).
-- El Barómetro no se hizo en 2020 y 2021. Desde 2020 hay ruptura de serie de recursos
-- humanos en Cataluña.
with areas(area, cod_ccaa) as (
    values ('espana', '00'), ('andalucia', '01'), ('aragon', '02'), ('asturias', '03'),
           ('baleares', '04'), ('canarias', '05'), ('cantabria', '06'), ('castillayleon', '07'),
           ('castillalamancha', '08'), ('cataluna', '09'), ('comunidadvalenciana', '10'),
           ('extremadura', '11'), ('galicia', '12'), ('madrid', '13'), ('murcia', '14'),
           ('navarra', '15'), ('paisvasco', '16'), ('riojala', '17'), ('ceuta', '18'),
           ('melilla', '19')
),

datos as (
    select i.indicador, a.cod_ccaa, cast(i.anio as integer) as anio, i.valor
    from {{ source('raw_primaria', 'primaria_inclasns') }} i
    join areas a on a.area = i.area
    where i.sexo = 'total'
),

repetidos as (
    -- indicador y año cuyo valor es idéntico al del año anterior en todas las áreas
    select d.indicador, d.anio
    from datos d
    join datos p on p.indicador = d.indicador and p.cod_ccaa = d.cod_ccaa and p.anio = d.anio - 1
    group by 1, 2
    having count(*) >= 15 and bool_and(abs(d.valor - p.valor) < 1e-9)
),

limpios as (
    select d.* from datos d
    anti join repetidos r on r.indicador = d.indicador and r.anio = d.anio
),

ancho as (
    select
        cod_ccaa, anio,
        max(valor) filter (where indicador = 'medicos_ap_por_1000_asig') as medicos_ap_por_1000_asig,
        max(valor) filter (where indicador = 'enfermeras_ap_por_1000_asig') as enfermeras_ap_por_1000_asig,
        max(valor) filter (where indicador = 'consultas_medicina_por_hab') as consultas_medicina_por_hab,
        max(valor) filter (where indicador = 'consultas_enfermeria_por_hab') as consultas_enfermeria_por_hab,
        max(valor) filter (where indicador = 'urgencias_ap_por_1000') as urgencias_ap_por_1000_hab,
        max(valor) filter (where indicador = 'urgencias_hosp_por_1000_hab') as urgencias_hosp_por_1000_hab,
        max(valor) filter (where indicador = 'cita_24_48h_pct') as cita_24_48h_pct,
        max(valor) filter (where indicador = 'valoracion_ap_pct') as valoracion_ap_pct,
        max(valor) filter (where indicador = 'valoracion_ae_pct') as valoracion_ae_pct,
        max(valor) filter (where indicador = 'satisfaccion_sistema') as satisfaccion_sistema
    from limpios
    group by 1, 2
),

laborables as (
    select cast(year(d) as integer) as anio,
           cast(count(*) filter (where isodow(d) <= 5) - 14 as integer) as dias_laborables
    from generate_series(timestamp '2000-01-01', timestamp '2030-12-31', interval 1 day) t(d)
    group by 1
)

select
    a.cod_ccaa,
    case when a.cod_ccaa = '00' then 'España' else t.nombre end as ccaa,
    a.anio,
    a.medicos_ap_por_1000_asig,
    a.enfermeras_ap_por_1000_asig,
    a.enfermeras_ap_por_1000_asig / nullif(a.medicos_ap_por_1000_asig, 0) as enfermeras_por_medico_ap,
    a.consultas_medicina_por_hab,
    a.consultas_enfermeria_por_hab,
    a.urgencias_ap_por_1000_hab,
    a.urgencias_hosp_por_1000_hab,
    a.cita_24_48h_pct,
    a.valoracion_ap_pct,
    a.valoracion_ae_pct,
    a.satisfaccion_sistema,
    l.dias_laborables,
    a.consultas_medicina_por_hab / nullif(a.medicos_ap_por_1000_asig / 1000.0, 0)
        / l.dias_laborables as consultas_por_medico_dia
from ancho a
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = a.cod_ccaa
left join laborables l on l.anio = a.anio
order by a.anio, a.cod_ccaa
