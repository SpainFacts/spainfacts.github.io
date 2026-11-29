-- España en cifras: una fila por indicador y año, con el valor ya ajustado (por habitante o en
-- euros constantes cuando el catálogo lo pide) y su comparación con el año anterior, con hace
-- cinco y con hace diez años. Elaboración propia sobre tablas ya publicadas en SpainFacts;
-- método en docs/elaboracion-propia/cifras.md.
--
-- Reglas:
--   * Solo años completos: hasta el último año con IPC de los doce meses (deflactor.meses = 12).
--     El año en curso no entra aunque la tabla de origen lo tenga.
--   * por_habitantes: divide el valor bruto por la población residente en España (1 de enero,
--     poblacion_territorios) y multiplica por esa cifra (1 = por habitante, 1000 = por 1.000...).
--   * deflactar: multiplica por el factor del deflactor (euros constantes del año base).
--   * Referencias de 5 y 10 años: la observación más reciente que tenga como mucho ese año
--     (anio - 5, anio - 10), con una holgura de dos años para series no anuales (PISA, elecciones).
with catalogo as (
    select * from {{ ref('cifras_catalogo') }}
),

ultimo_anio_completo as (
    select max(anio) as anio from {{ ref('deflactor') }} where meses = 12
),

poblacion as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),

ajustado as (
    select
        v.indicador_id,
        v.anio,
        v.valor_bruto
            * case when c.deflactar then d.factor else 1 end
            / case when c.por_habitantes is not null then p.poblacion / c.por_habitantes else 1 end
            as valor,
        case when c.deflactar or c.unidad like 'euros constantes%' then d.anio_base end as anio_base
    from {{ ref('stg_cifras_valores') }} v
    join catalogo c using (indicador_id)
    left join {{ ref('deflactor') }} d on d.anio = v.anio
    left join poblacion p on p.anio = v.anio
    where v.anio <= (select anio from ultimo_anio_completo)
      and v.valor_bruto is not null
),

serie as (
    select * from ajustado where valor is not null and isfinite(valor)
),

con_referencias as (
    select
        a.indicador_id,
        a.anio,
        a.valor,
        a.anio_base,
        b1.valor as valor_1,
        case when a.anio - b5.anio <= 7 then b5.anio end as anio_5,
        case when a.anio - b5.anio <= 7 then b5.valor end as valor_5,
        case when a.anio - b10.anio <= 12 then b10.anio end as anio_10,
        case when a.anio - b10.anio <= 12 then b10.valor end as valor_10
    from serie a
    left join serie b1
        on b1.indicador_id = a.indicador_id and b1.anio = a.anio - 1
    asof left join serie b5
        on b5.indicador_id = a.indicador_id and b5.anio <= a.anio - 5
    asof left join serie b10
        on b10.indicador_id = a.indicador_id and b10.anio <= a.anio - 10
)

select
    r.indicador_id,
    c.tema,
    c.orden_tema,
    c.orden,
    c.nombre,
    c.unidad,
    c.decimales,
    c.sentido,
    c.variacion,
    r.anio,
    r.valor,
    r.anio_base,
    r.valor_1,
    r.anio_5,
    r.valor_5,
    r.anio_10,
    r.valor_10,
    r.valor - r.valor_1 as dif_1,
    r.valor - r.valor_5 as dif_5,
    r.valor - r.valor_10 as dif_10,
    100.0 * (r.valor - r.valor_1) / nullif(abs(r.valor_1), 0) as var_1_pct,
    100.0 * (r.valor - r.valor_5) / nullif(abs(r.valor_5), 0) as var_5_pct,
    100.0 * (r.valor - r.valor_10) / nullif(abs(r.valor_10), 0) as var_10_pct,
    c.tabla as tabla_origen,
    c.origen as tema_origen,
    c.fuente,
    c.url_fuente,
    c.pagina
from con_referencias r
join catalogo c using (indicador_id)
order by c.orden, r.anio
