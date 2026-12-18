---
title: "Moving into and out of unemployment"
description: "Movements between employment, unemployment and inactivity across consecutive quarters. The arrow shows previous → current status. Persons, both sexes, Spain. These are not individual probabilities; unknown previous status is excluded."
i18n_origen: 281da86ccd9b
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Moving into and out of unemployment

Movements between employment, unemployment and inactivity across consecutive quarters. The arrow shows previous → current status. Persons, both sexes, Spain. These are not individual probabilities; unknown previous status is excluded.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'flujos'
```

<ExploradorVida data={datos} tema="flujos" />
