---
title: "Eguneroko arrakala digitala"
description: "Inkestaren aurreko hiru hilabeteetan Internet erabili zuten 16–74 urteko pertsonen ehunekoa. Konparatu lurraldeak eta bilakaera. Internet erabiltzeak ez du gaitasun digitala esan nahi; serieak ez ditu 74 urtetik gorakoak barne hartzen."
i18n_origen: c3858128048c
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Eguneroko arrakala digitala

Inkestaren aurreko hiru hilabeteetan Internet erabili zuten 16–74 urteko pertsonen ehunekoa. Konparatu lurraldeak eta bilakaera. Internet erabiltzeak ez du gaitasun digitala esan nahi; serieak ez ditu 74 urtetik gorakoak barne hartzen.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'digital'
```

<ExploradorVida data={datos} tema="digital" />
