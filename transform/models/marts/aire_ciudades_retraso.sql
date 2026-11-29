-- Elaboración propia (método en docs/elaboracion-propia/aire.md): «años de retraso» de
-- cada municipio con estaciones respecto al límite de la UE para 2030 (Directiva (UE)
-- 2024/2881: NO2 20 µg/m³, PM2.5 10 µg/m³ de media anual), proyectando en línea recta
-- la tendencia de su peor estación en los últimos diez años.
--   valor_ultimo: peor estación del municipio en el último año con dato;
--   pendiente_anual: pendiente de la recta de mínimos cuadrados de la peor estación de
--     cada año sobre el año (µg/m³ por año), con al menos 6 años en la ventana de diez;
--   anio_cumple: año en que la recta baja del límite (si ya está por debajo, el último
--     año con dato; nunca antes del año siguiente al último dato si aún lo supera);
--   retraso_anios: anio_cumple - 2030 (positivo: llegaría tarde).
--   Una pendiente de menos de 0,1 µg/m³ al año a la baja se trata como «sin tendencia a
--   la baja» (proyectar una recta casi plana da fechas sin sentido, a decenios vista).
-- Es una aproximación: las concentraciones no bajan en línea recta, dependen del tiempo
-- meteorológico y de las medidas que se tomen; la peor estación puede cambiar de un año
-- a otro y las estaciones abren y cierran.
with serie as (
    select anio, cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa, contaminante,
        max_ugm3, media_ugm3, estacion_peor, poblacion
    from {{ ref('aire_municipios') }}
    where contaminante in ('NO2', 'PM2.5')
),

ultimo as (
    select cod_mun, contaminante, max(anio) as anio_ultimo
    from serie
    group by cod_mun, contaminante
),

ventana as (
    select s.*
    from serie s
    join ultimo u using (cod_mun, contaminante)
    where s.anio > u.anio_ultimo - 10
),

limite as (
    select contaminante, valor as limite_2030
    from {{ ref('aire_umbrales') }}
    where metrica = 'media' and umbral = 'Límite UE 2030'
),

tendencia as (
    select
        cod_mun, contaminante,
        count(*) as n_anios_tendencia,
        min(anio) as anio_desde,
        max(anio) as anio_ultimo,
        regr_slope(max_ugm3, anio) as pendiente,
        regr_intercept(max_ugm3, anio) as ordenada,
        arg_max(max_ugm3, anio) as valor_ultimo,
        arg_max(media_ugm3, anio) as media_ultimo,
        arg_max(estacion_peor, anio) as estacion_peor,
        any_value(municipio) as municipio,
        any_value(cod_prov) as cod_prov,
        any_value(provincia) as provincia,
        any_value(cod_ccaa) as cod_ccaa,
        any_value(ccaa) as ccaa,
        arg_max(poblacion, anio) as poblacion
    from ventana
    group by cod_mun, contaminante
),

calc as (
    select
        t.*,
        l.limite_2030,
        case
            when t.valor_ultimo <= l.limite_2030 then t.anio_ultimo
            when t.n_anios_tendencia >= 6 and t.pendiente <= -0.1
                then greatest(t.anio_ultimo + 1, ceil((l.limite_2030 - t.ordenada) / t.pendiente))
        end as anio_cumple
    from tendencia t
    join limite l using (contaminante)
)

select
    cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa, poblacion,
    contaminante,
    limite_2030,
    anio_desde,
    anio_ultimo,
    n_anios_tendencia,
    round(valor_ultimo, 1) as valor_ultimo,
    round(media_ultimo, 1) as media_ultimo,
    estacion_peor,
    round(pendiente, 2) as pendiente_anual,
    cast(anio_cumple as integer) as anio_cumple,
    cast(anio_cumple as integer) - 2030 as retraso_anios,
    case
        when valor_ultimo <= limite_2030 then 'Ya cumple'
        when n_anios_tendencia < 6 then 'Sin serie suficiente'
        when pendiente > -0.1 then 'Sin tendencia a la baja'
        when anio_cumple <= 2030 then 'Cumpliría a tiempo'
        else 'Llegaría tarde'
    end as situacion
from calc
-- solo municipios que siguen midiendo (dato en el último o el penúltimo año)
where anio_ultimo >= (select max(anio) from serie) - 1
