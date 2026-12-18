---
title: "Entrar i sortir de l’atur"
description: "Moviments entre ocupació, atur i inactivitat entre trimestres consecutius. La fletxa indica situació anterior → actual. Persones, ambdós sexes, Espanya. No són probabilitats individuals; se n’exclou la situació anterior desconeguda."
i18n_origen: 281da86ccd9b
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Entrar i sortir de l’atur

Moviments entre ocupació, atur i inactivitat entre trimestres consecutius. La fletxa indica situació anterior → actual. Persones, ambdós sexes, Espanya. No són probabilitats individuals; se n’exclou la situació anterior desconeguda.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'flujos'
```

<ExploradorVida data={datos} tema="flujos" />
