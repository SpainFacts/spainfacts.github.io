---
title: "The everyday digital divide"
description: "Share of people aged 16–74 who used the internet in the three months before the survey. Compare territories and trends. Internet use is not equivalent to digital skills; this series excludes people over 74."
i18n_origen: c3858128048c
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# The everyday digital divide

Share of people aged 16–74 who used the internet in the three months before the survey. Compare territories and trends. Internet use is not equivalent to digital skills; this series excludes people over 74.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'digital'
```

<ExploradorVida data={datos} tema="digital" />
