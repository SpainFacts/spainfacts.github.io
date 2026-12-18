---
title: "Fenda dixital cotiá"
description: "Porcentaxe de persoas de 16 a 74 anos que usaron Internet nos tres meses anteriores á enquisa. Compara territorios e evolución. O uso non equivale a competencias dixitais; a serie exclúe os maiores de 74 anos."
i18n_origen: c3858128048c
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Fenda dixital cotiá

Porcentaxe de persoas de 16 a 74 anos que usaron Internet nos tres meses anteriores á enquisa. Compara territorios e evolución. O uso non equivale a competencias dixitais; a serie exclúe os maiores de 74 anos.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'digital'
```

<ExploradorVida data={datos} tema="digital" />
