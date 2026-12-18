---
title: "Tu coste de vida"
description: "Explora el gasto medio por hogar y modifica tu cesta. La EPF incluye alquileres imputados para viviendas en propiedad; sustituye esos importes por los de tu presupuesto. La estimación aplica las tasas anuales del IPC a pesos fijos: no mide el nivel de precios entre regiones ni predice tu gasto futuro."
---

<script>
 import CosteVida from '../../../../../../src/lib/components/CosteVida.svelte';
</script>

# Tu coste de vida

Explora el gasto medio por hogar y modifica tu cesta. La EPF incluye alquileres imputados para viviendas en propiedad; sustituye esos importes por los de tu presupuesto. La estimación aplica las tasas anuales del IPC a pesos fijos: no mide el nivel de precios entre regiones ni predice tu gasto futuro.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'epf'
```

```sql precios
SELECT * FROM mother.mercado_ipc_grupos WHERE NOT es_general AND mes = (SELECT max(mes) FROM mother.mercado_ipc_grupos WHERE NOT es_general)
```

<CosteVida data={datos} precios={precios} />
