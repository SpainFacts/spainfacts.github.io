-- Tipos de cotización a la Seguridad Social del Régimen General (empresa y trabajador, % de
-- la base) por año, concepto y contrato, del seed nomina_cotizaciones (Órdenes de cotización).
select
    anio,
    concepto,
    case concepto
        when 'contingencias_comunes' then 'Contingencias comunes (pensiones, bajas...)'
        when 'desempleo' then 'Desempleo'
        when 'fogasa' then 'Fondo de Garantía Salarial'
        when 'formacion_profesional' then 'Formación profesional'
        when 'at_ep' then 'Accidentes de trabajo y enfermedades profesionales'
        when 'mei' then 'Mecanismo de equidad intergeneracional'
        when 'solidaridad' then 'Cotización de solidaridad'
    end as concepto_nombre,
    contrato,
    tipo_empresa_pct,
    tipo_trabajador_pct,
    desde_x_base_maxima,
    hasta_x_base_maxima,
    referencia
from {{ ref('nomina_cotizaciones') }}
