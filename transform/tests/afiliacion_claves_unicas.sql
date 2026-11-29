-- Tema Afiliación: cada tabla sin filas repetidas en su clave.
select 'afiliacion_mensual' as tabla, cast(fecha as varchar) || '|' || sector as clave, count(*) as n
from {{ ref('afiliacion_mensual') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_territorio' as tabla, nivel || '|' || cod || '|' || cast(fecha as varchar) as clave, count(*) as n
from {{ ref('afiliacion_territorio') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_sector' as tabla, cast(fecha as varchar) || '|' || cnae || '|' || division as clave, count(*) as n
from {{ ref('afiliacion_sector') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_sector_cambio' as tabla, nivel || '|' || codigo as clave, count(*) as n
from {{ ref('afiliacion_sector_cambio') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_perfil' as tabla, cast(fecha as varchar) || '|' || sexo || '|' || tramo_edad as clave, count(*) as n
from {{ ref('afiliacion_perfil') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_smi_ccaa' as tabla, cod || '|' || anio as clave, count(*) as n
from {{ ref('afiliacion_smi_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_smi_ue' as tabla, cod_pais || '|' || cast(fecha as varchar) as clave, count(*) as n
from {{ ref('afiliacion_smi_ue') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_smi_kaitz' as tabla, cod_pais || '|' || anio as clave, count(*) as n
from {{ ref('afiliacion_smi_kaitz') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_smi_alcance' as tabla, anio || '|' || sexo || '|' || jornada || '|' || tramo as clave, count(*) as n
from {{ ref('afiliacion_smi_alcance') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_temporalidad' as tabla, cast(fecha as varchar) || '|' || sector || '|' || sexo as clave, count(*) as n
from {{ ref('afiliacion_temporalidad') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_temporalidad_ue' as tabla, cod_pais || '|' || anio || '|' || nacionalidad as clave, count(*) as n
from {{ ref('afiliacion_temporalidad_ue') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_contratos' as tabla, nivel || '|' || cod || '|' || cast(fecha as varchar) as clave, count(*) as n
from {{ ref('afiliacion_contratos') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_contratos_edad' as tabla, cast(fecha as varchar) || '|' || sexo || '|' || tramo_edad as clave, count(*) as n
from {{ ref('afiliacion_contratos_edad') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_contratos_registrados' as tabla, nivel || '|' || cod || '|' || cast(fecha as varchar) as clave, count(*) as n
from {{ ref('afiliacion_contratos_registrados') }} group by 1, 2 having count(*) > 1
union all
select 'afiliacion_extranjeros' as tabla, cod_pais || '|' || cast(fecha as varchar) as clave, count(*) as n
from {{ ref('afiliacion_extranjeros') }} group by 1, 2 having count(*) > 1
