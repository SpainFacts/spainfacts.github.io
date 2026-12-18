---
title: "Langabezian sartu eta irten"
description: "Enpleguaren, langabeziaren eta jarduerarik ezaren arteko mugimenduak ondoz ondoko hiruhilekoetan. Geziak aurreko egoera → oraingoa adierazten du. Pertsonak, bi sexuak, Espainia. Ez dira banakako probabilitateak; aurreko egoera ezezaguna baztertzen da."
i18n_origen: 281da86ccd9b
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Langabezian sartu eta irten

Enpleguaren, langabeziaren eta jarduerarik ezaren arteko mugimenduak ondoz ondoko hiruhilekoetan. Geziak aurreko egoera → oraingoa adierazten du. Pertsonak, bi sexuak, Espainia. Ez dira banakako probabilitateak; aurreko egoera ezezaguna baztertzen da.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'flujos'
```

<ExploradorVida data={datos} tema="flujos" />
