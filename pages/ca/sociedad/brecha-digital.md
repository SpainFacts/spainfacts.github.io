---
title: "Bretxa digital quotidiana"
description: "Percentatge de persones de 16 a 74 anys que van utilitzar Internet en els tres mesos anteriors a l’enquesta. Compara territoris i evolució. L’ús no equival a competències digitals; la sèrie exclou els majors de 74 anys."
i18n_origen: c3858128048c
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Bretxa digital quotidiana

Percentatge de persones de 16 a 74 anys que van utilitzar Internet en els tres mesos anteriors a l’enquesta. Compara territoris i evolució. L’ús no equival a competències digitals; la sèrie exclou els majors de 74 anys.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'digital'
```

<ExploradorVida data={datos} tema="digital" />
