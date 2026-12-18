---
title: "Brecha digital cotidiana"
description: "Porcentaje de personas de 16 a 74 años que utilizaron Internet en los tres meses anteriores a la encuesta. Compara territorios y evolución. Usar Internet no equivale a dominar competencias digitales; esta serie no cubre a mayores de 74 años."
---

<script>
 import ExploradorVida from '../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Brecha digital cotidiana

Porcentaje de personas de 16 a 74 años que utilizaron Internet en los tres meses anteriores a la encuesta. Compara territorios y evolución. Usar Internet no equivale a dominar competencias digitales; esta serie no cubre a mayores de 74 años.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'digital'
```

<ExploradorVida data={datos} tema="digital" />
