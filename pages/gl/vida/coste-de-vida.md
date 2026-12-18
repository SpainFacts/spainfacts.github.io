---
title: "O teu custo de vida"
description: "Explora o gasto medio por fogar e modifica a túa cesta. A EPF inclúe alugueiros imputados para vivendas en propiedade; substitúeos polo teu orzamento. A estimación aplica taxas anuais do IPC a pesos fixos: non compara niveis de prezos rexionais nin predí o gasto futuro."
i18n_origen: face8086cfa1
---

<script>
 import CosteVida from '../../../../../../../src/lib/components/CosteVida.svelte';
</script>

# O teu custo de vida

Explora o gasto medio por fogar e modifica a túa cesta. A EPF inclúe alugueiros imputados para vivendas en propiedade; substitúeos polo teu orzamento. A estimación aplica taxas anuais do IPC a pesos fixos: non compara niveis de prezos rexionais nin predí o gasto futuro.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'epf'
```

```sql precios
SELECT * FROM mother.mercado_ipc_grupos WHERE NOT es_general AND mes = (SELECT max(mes) FROM mother.mercado_ipc_grupos WHERE NOT es_general)
```

<CosteVida data={datos} precios={precios} />
