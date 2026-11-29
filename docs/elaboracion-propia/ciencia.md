# Ciencia e innovación: presupuesto aprobado frente a ejecutado y años de retraso

**Elaboración propia.** Página: [/economia/ciencia-e-innovacion](https://spainfacts.org/economia/ciencia-e-innovacion). Código: `ingestion/ciencia.py`, `transform/models/staging/stg_ciencia_presupuesto.sql`, `transform/models/marts/ciencia_presupuesto_estado.sql`, `ciencia_presupuesto_ccaa.sql`, `ciencia_retraso_ue.sql` y `ciencia_retraso_paises.sql`.

## 1. Presupuesto de I+D+I aprobado frente a gastado

### Qué se mide

Cuánto del dinero que los presupuestos aprueban para investigación, desarrollo e innovación se gasta de verdad cada año, separando los préstamos (operaciones financieras) de las subvenciones y el gasto directo (operaciones no financieras). Ningún organismo publica este cociente sobre lo **aprobado**: la estadística oficial lo calcula sobre los créditos definitivos, que cambian durante el año.

### Fuente

Ministerio de Ciencia, Innovación y Universidades, Sistema de Información sobre Ciencia, Tecnología e Innovación (SICTI), «Estadística de créditos presupuestarios de I+D+I», tabla 1.1 de sus dos libros (Administración General del Estado, con datos de ejecución de la IGAE, y comunidades autónomas). Millones de euros corrientes de créditos iniciales, créditos definitivos y obligaciones reconocidas netas por grupo de gasto y capítulo, 2017 en adelante; el último año es provisional.

- Grupos: total I+D+I, **Política de gasto 46** «Investigación, desarrollo, innovación y digitalización» (la que concentra casi todo el dinero), otras políticas con programas de I+D+I y fondos generales universitarios.
- El «Estado» de esta estadística incluye los organismos autónomos y agencias (Agencia Estatal de Investigación, Instituto de Salud Carlos III, organismos públicos de investigación). Por eso sus cifras son mayores que las del subsector Estado de la resolución mensual de la IGAE en el BOE (en 2023, 17.767 frente a 14.410 millones de créditos iniciales de la Política 46).

### Fórmulas

- `ejecucion_inicial_pct` = obligaciones reconocidas netas / créditos iniciales × 100 (lo gastado sobre lo aprobado por las Cortes o el Parlamento autonómico).
- `ejecucion_pct` = obligaciones / créditos definitivos × 100 (la tasa habitual de las estadísticas oficiales).
- `sin_ejecutar_meur_real` = (créditos iniciales − obligaciones) × factor del deflactor. Negativo si se gastó más de lo aprobado (créditos añadidos durante el año).
- Operaciones no financieras = capítulos 1 a 7 (personal, bienes y servicios, transferencias corrientes, inversiones, transferencias de capital: sobre todo subvenciones). Operaciones financieras = capítulos 8 y 9 (sobre todo capítulo 8, activos financieros: préstamos a empresas y centros y aportaciones de capital).
- Euros constantes: IPC medio anual del INE (`deflactor`, euros del último año completo). Por habitante: padrón del INE (`poblacion_territorios`).
- Acumulado de la página: suma de 2017 al último año cerrado (sin el provisional) de lo aprobado y lo gastado en euros constantes.

### Por qué importa la separación

Los préstamos dependen de que empresas y centros los pidan, con condiciones (avales, devolución) que muchos no aceptan. Si se suman a las subvenciones, el presupuesto de I+D+I parece más grande de lo que se gasta: entre 2017 y 2020 se gastó cada año entre el 18 % y el 25 % de los préstamos aprobados, frente a cerca del 90 % de las subvenciones y el gasto directo.

### Limitaciones

- 2024 y 2025 son años con el presupuesto de 2023 prorrogado: los créditos iniciales son los de 2023 y durante el año se añaden créditos (en 2025, provisional, los préstamos ejecutados superan a los aprobados).
- Desde 2021 el presupuesto incluye los fondos del Mecanismo de Recuperación y Resiliencia (MRR), que el Estado sí cuenta. En las comunidades la estadística los excluye (vienen en otra pestaña que no se carga).
- Las obligaciones reconocidas de un préstamo son el dinero que sale; no se descuentan las devoluciones de años posteriores.
- La serie empieza en 2017: el Ministerio solo publica en abierto desde ese año la ejecución por capítulos. Las webs de la IGAE y de la SEPG prohíben los robots, así que no se reconstruyen años anteriores.

## 2. Años de retraso frente a la UE en gasto en I+D

### Qué se mide

Dos maneras de traducir a años la distancia entre el gasto en I+D de España y el de la UE-27, ambas sobre el gasto interno total en I+D en % del PIB de Eurostat (`rd_e_gerdfund`, todos los sectores y orígenes).

1. **Con el ritmo reciente** (`ciencia_retraso_ue`). Ritmo = (valor del año − valor diez años antes) / 10, en puntos del PIB al año, para España y para la UE-27.
   - `anios_hasta_ue_actual` = (UE − España) / ritmo de España: años para llegar al nivel que la UE tiene hoy.
   - `anios_hasta_3pct` = (3 − España) / ritmo de España: años para llegar al objetivo europeo del 3 % del PIB.
   - `anios_hasta_alcanzar_ue` = (UE − España) / (ritmo de España − ritmo de la UE), solo si España sube más deprisa; si no, NULL (a ese ritmo no la alcanza).
   - `anios_retraso_minimo`: la UE-27 ya superaba el nivel de España de cada año en 1995, primer año de su serie; el retraso es al menos de los años transcurridos desde 1995.
2. **Con la historia de cada país** (`ciencia_retraso_paises`). Para el último año con dato de España, el primer año en que cada país gastó al menos ese mismo porcentaje del PIB, y los años transcurridos (`anios_ventaja`). Si el país ya lo superaba en su primer dato, `ventaja_minima` = verdadero y la ventaja real es mayor. Los países que hoy gastan menos que España no tienen ventaja (NULL).

### Limitaciones

- Son extrapolaciones lineales del pasado reciente, no previsiones: el ritmo cambia con el ciclo económico (el PIB también está en el denominador) y con los fondos europeos.
- La medida en % del PIB no corrige los distintos niveles de renta; la página da también el gasto por habitante en euros constantes.
- Las series de algunos países empiezan tarde, de ahí la marca de «al menos».
