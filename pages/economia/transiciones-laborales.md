---
title: "Entrar y salir del paro"
description: "Movimientos entre empleo, paro e inactividad de un trimestre al siguiente. La flecha indica situación anterior → situación actual. Personas, ambos sexos, España. No son probabilidades individuales; no se incluyen los casos sin situación anterior conocida."
---

<script>
 import ExploradorVida from '../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Entrar y salir del paro

Movimientos entre empleo, paro e inactividad de un trimestre al siguiente. La flecha indica situación anterior → situación actual. Personas, ambos sexos, España. No son probabilidades individuales; no se incluyen los casos sin situación anterior conocida.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'flujos'
```

<ExploradorVida data={datos} tema="flujos" />
