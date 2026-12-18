---
title: "El teu cost de vida"
description: "Explora la despesa mitjana per llar i modifica la teva cistella. L’EPF inclou lloguers imputats per a habitatges en propietat; substitueix-los pel teu pressupost. L’estimació aplica taxes anuals de l’IPC a pesos fixos: no compara nivells de preus regionals ni prediu la despesa futura."
i18n_origen: face8086cfa1
---

<script>
 import CosteVida from '../../../../../../../src/lib/components/CosteVida.svelte';
</script>

# El teu cost de vida

Explora la despesa mitjana per llar i modifica la teva cistella. L’EPF inclou lloguers imputats per a habitatges en propietat; substitueix-los pel teu pressupost. L’estimació aplica taxes anuals de l’IPC a pesos fixos: no compara nivells de preus regionals ni prediu la despesa futura.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'epf'
```

```sql precios
SELECT * FROM mother.mercado_ipc_grupos WHERE NOT es_general AND mes = (SELECT max(mes) FROM mother.mercado_ipc_grupos WHERE NOT es_general)
```

<CosteVida data={datos} precios={precios} />
