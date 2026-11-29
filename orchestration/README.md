# Stack de datos: Dagster + dlt + dbt

```
Dagster (tu servidor, schedule 6:00 Europe/Madrid)
  ├─ ingesta   ingestion/ine.py  (dlt)  ──►  MotherDuck raw.ine_ipc / raw.ine_paro
  ├─ transform transform/        (dbt)  ──►  staging.* (vistas) y main.ipc / main.unemployment
  └─ deploy_web: repository_dispatch ───►  GitHub Actions ──► Evidence ──► GitHub Pages
```

Los marts se escriben en `main` con los nombres que ya esperan las fuentes de
Evidence (`sources/mother/*.sql`), así que Evidence no necesita cambios de
conexión. Ojo: `main.ipc` y `main.unemployment` ahora traen **todas** las
series del INE con columnas `date`, `value`, `serie`, `cod_serie` — las
páginas deben filtrar por serie.

## En el servidor

```bash
git clone https://github.com/SpainFacts/spainfacts.github.io.git && cd spainfacts.github.io
cp .env.example .env   # rellena MOTHERDUCK_TOKEN, GITHUB_DISPATCH_TOKEN, DAGSTER_PG_PASSWORD
docker compose up -d --build
```

UI en `http://<servidor>:3000` (no la expongas a internet sin auth delante:
Dagster OSS no trae login; usa un reverse proxy con basic auth o VPN/Tailscale).
Activa el schedule `actualizacion_diaria` desde la UI (Automation) la primera vez.

Actualizar: `git pull && docker compose up -d --build`.

## En local (desarrollo)

```bash
uv venv && uv pip install -r orchestration/requirements.txt
set MOTHERDUCK_TOKEN=...                          # o export en bash
uv run dagster dev -m orchestration.definitions   # desde la raíz del repo
```

`dagster dev` genera el manifest de dbt automáticamente; en Docker lo hace el
`entrypoint.sh` con `dbt parse`.

## Jobs y schedules

| Job | Schedule (Europe/Madrid) | Qué carga |
|---|---|---|
| `actualizacion_diaria` | 06:00 cada día | grupo `ingesta` (fuentes diarias: REE, ESIOS, AEMET, carburantes, luz...) + dbt + deploy |
| `actualizacion_mensual` | 03:00 el día 2 | grupo `ingesta_mensual` (datos anuales o mensuales lentos; casi todos los temas) + dbt + deploy |
| `actualizacion_cargos` | 03:00 los lunes, **apagado por defecto** | grupo `ingesta_cargos` (diputados y senadores) y solo lo que depende de él en dbt + deploy |

`cargos` va aparte porque el robots.txt del Senado solo admite robots entre las 02:00 y
las 06:00 y con 60 s entre peticiones; fuera de esa franja la ingesta usa su caché (menos
de 7 días) y sin caché falla, así que la primera carga tiene que caer dentro de la franja.

Para elegir grupo de un tema nuevo: `ingesta_mensual` salvo que la fuente publique cada
día y la carga sea barata con caché. Además del `@dlt_assets`, el tema va en
`PIPELINE_POR_TEMA` para que su source dbt `raw_<tema>` se case con los assets
`dlt_<tema>_<recurso>`. Las variables opcionales de cada tema están en `.env.example`.

## Notas

- `dbt build` ejecuta también los tests; si un test falla, `deploy_web` no se
  ejecuta y la web sigue publicada con los últimos datos buenos.
- Para añadir una fuente nueva: recurso dlt en `ingestion/`, entrada en
  `transform/models/sources.yml`, modelos staging/mart, y listo — Dagster la
  recoge sola en el grafo.
- Todas las tablas que lee la web salen ya de este stack (dlt + dbt), incluidas
  la población por provincia (INE 56945) y los observatorios, que antes cargaban
  los scripts de `scripts/`. Esos scripts ya no se usan.
- Para trabajar sin MotherDuck (DuckDB local): [docs/desarrollo-local.md](../docs/desarrollo-local.md).
