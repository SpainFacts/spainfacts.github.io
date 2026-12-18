---
title: "Entrar e saír do paro"
description: "Movementos entre emprego, paro e inactividade entre trimestres consecutivos. A frecha indica situación anterior → actual. Persoas, ambos sexos, España. Non son probabilidades individuais; exclúese a situación anterior descoñecida."
i18n_origen: 281da86ccd9b
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Entrar e saír do paro

Movementos entre emprego, paro e inactividade entre trimestres consecutivos. A frecha indica situación anterior → actual. Persoas, ambos sexos, España. Non son probabilidades individuais; exclúese a situación anterior descoñecida.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'flujos'
```

<ExploradorVida data={datos} tema="flujos" />
