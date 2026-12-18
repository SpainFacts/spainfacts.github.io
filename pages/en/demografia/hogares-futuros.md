---
title: "Households in Spain in 2040"
description: "INE household projections for 2026–2041 by size and territory. “1” means one person; “4 y más” groups four or more. Scenarios depend on INE assumptions; they are not observations or a direct measure of housing or care demand."
i18n_origen: 46ecfe1a27fd
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Households in Spain in 2040

INE household projections for 2026–2041 by size and territory. “1” means one person; “4 y más” groups four or more. Scenarios depend on INE assumptions; they are not observations or a direct measure of housing or care demand.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'hogares'
```

<ExploradorVida data={datos} tema="hogares" />
