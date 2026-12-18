---
title: "Your cost of living"
description: "Explore average household spending and edit your basket. The household budget survey includes imputed rent for owner-occupied homes; replace it with your own budget. This estimate applies annual CPI rates to fixed weights: it does not compare regional price levels or predict future spending."
i18n_origen: face8086cfa1
---

<script>
 import CosteVida from '../../../../../../../src/lib/components/CosteVida.svelte';
</script>

# Your cost of living

Explore average household spending and edit your basket. The household budget survey includes imputed rent for owner-occupied homes; replace it with your own budget. This estimate applies annual CPI rates to fixed weights: it does not compare regional price levels or predict future spending.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'epf'
```

```sql precios
SELECT * FROM mother.mercado_ipc_grupos WHERE NOT es_general AND mes = (SELECT max(mes) FROM mother.mercado_ipc_grupos WHERE NOT es_general)
```

<CosteVida data={datos} precios={precios} />
