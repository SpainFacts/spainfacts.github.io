---
title: "What would a home cost you?"
description: "Enter income and floor area to explore indicative affordability. Purchase uses appraised value per m²; rent uses the source median and does not adjust to the entered area. Amounts are nominal for the displayed year."
i18n_origen: 811eacd2eb31
---

<script>
 import AccesoVivienda from '../../../../../../../src/lib/components/AccesoVivienda.svelte';
</script>

# What would a home cost you?

Enter your income and floor area to estimate the purchase cost and rent burden.

```sql datos
SELECT * FROM mother.vivienda_esfuerzo WHERE nivel = 'ccaa'
```

<AccesoVivienda data={datos} />

Rent uses the available median and does not adjust to floor area. Purchase estimates use appraised value per m². Amounts are in euros of the stated year.
