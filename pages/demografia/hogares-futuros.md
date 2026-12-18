---
title: "La España de los hogares de 2040"
description: "Proyecciones del INE 2026–2041: explora hogares por tamaño y territorio. «1» significa una persona; «4 y más» es una categoría conjunta. Son escenarios sujetos a las hipótesis del INE, no observaciones ni una medida directa de demanda de vivienda o cuidados."
---

<script>
 import ExploradorVida from '../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# La España de los hogares de 2040

Proyecciones del INE 2026–2041: explora hogares por tamaño y territorio. «1» significa una persona; «4 y más» es una categoría conjunta. Son escenarios sujetos a las hipótesis del INE, no observaciones ni una medida directa de demanda de vivienda o cuidados.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'hogares'
```

<ExploradorVida data={datos} tema="hogares" />
