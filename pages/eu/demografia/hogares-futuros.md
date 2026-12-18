---
title: "Espainiako etxeak 2040an"
description: "INEren etxe-proiekzioak, 2026–2041, tamainaren eta lurraldearen arabera. «1» pertsona bat da; «4 y más» lau edo gehiago. Hipotesien mendeko agertokiak dira, ez behaketak, ezta etxebizitza edo zaintza eskariaren neurri zuzena ere."
i18n_origen: 46ecfe1a27fd
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Espainiako etxeak 2040an

INEren etxe-proiekzioak, 2026–2041, tamainaren eta lurraldearen arabera. «1» pertsona bat da; «4 y más» lau edo gehiago. Hipotesien mendeko agertokiak dira, ez behaketak, ezta etxebizitza edo zaintza eskariaren neurri zuzena ere.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'hogares'
```

<ExploradorVida data={datos} tema="hogares" />
