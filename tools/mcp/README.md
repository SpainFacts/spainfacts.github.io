# spainfacts-mcp

MCP server to query the official public data of Spain published on [spainfacts.org](https://spainfacts.org) (more than 350 tables: economy, employment, public accounts, energy, elections, mobility, territories…) from Claude Code, Codex, GitHub Copilot, Cursor, Gemini CLI, Claude Desktop or any other MCP client.

It runs on your computer. Your client provides the model; queries run locally on DuckDB. No account, no API key and no SpainFacts server involved.

*[Versión en castellano más abajo.](#castellano)*

## Requirements

Node.js 20 or later. Nothing else: `npx` downloads the package the first time.

## Setup

**Claude Code**

```bash
claude mcp add spainfacts --scope user -- npx -y spainfacts-mcp
```

**Codex** (`~/.codex/config.toml`)

```toml
[mcp_servers.spainfacts]
command = "npx"
args = ["-y", "spainfacts-mcp"]
```

**GitHub Copilot in VS Code** (`.vscode/mcp.json`, or *MCP: Add Server* in the command palette; use the chat in Agent mode)

```json
{ "servers": { "spainfacts": { "type": "stdio", "command": "npx", "args": ["-y", "spainfacts-mcp"] } } }
```

**Cursor** (`~/.cursor/mcp.json`), **Copilot CLI** (`~/.copilot/mcp-config.json`), **Gemini CLI** (`~/.gemini/settings.json`), **Claude Desktop** (`claude_desktop_config.json`)

```json
{ "mcpServers": { "spainfacts": { "command": "npx", "args": ["-y", "spainfacts-mcp"] } } }
```

On Windows, if your client can't find `npx`, use `"command": "cmd"` and `"args": ["/c", "npx", "-y", "spainfacts-mcp"]`.

Restart the client and ask, for example: *"How many public employees per inhabitant does each region have?"*

## Tools

| Tool | What it does |
|---|---|
| `buscar_tablas` | Searches the catalog for tables about a topic |
| `describir_tabla` | Columns, ranges, possible values, sample rows and the spainfacts.org pages that use the table |
| `consultar_sql` | Runs one DuckDB `SELECT` over `mother.<table>` and returns up to 60 rows |

Table names, column names and descriptions are in Spanish. You can ask in any language.

## Data and cache

- It downloads `https://spainfacts.org/chat/catalogo.json` and then only the Parquet files of the tables it uses, into `~/.cache/spainfacts-mcp` (change it with `SPAINFACTS_CACHE`).
- File paths include a content hash. Each session keeps a consistent snapshot; call `actualizar_datos` to pick up a newer publication. Published data may lag the official source; responses identify their snapshot and publication date.
- `SPAINFACTS_URL` points the server to another copy of the site (for example, a preview).

## Updating

`npx -y spainfacts-mcp` may keep using a cached version. To force the latest one, use `spainfacts-mcp@latest` in the configuration. If the published catalog moves to a format your version doesn't understand, the server stops and tells you to update.

## Security

Read-only, in two layers: queries that are not a single `SELECT` over the tables are rejected, and DuckDB starts with external access disabled, access limited to the data folder and its configuration locked.

## License

Code: MIT. Data: each official source keeps its own terms of use; see [spainfacts.org/fuentes](https://spainfacts.org/fuentes).

---

<a id="castellano"></a>

# spainfacts-mcp (castellano)

Servidor MCP para consultar los datos públicos oficiales de España que publica [spainfacts.org](https://spainfacts.org) desde Claude Code, Codex, GitHub Copilot, Cursor, Gemini CLI, Claude Desktop u otro cliente MCP.

Corre en tu ordenador: el modelo lo pone tu cliente y las consultas las hace DuckDB en local. Sin cuenta, sin clave y sin servidores de SpainFacts.

## Requisitos

Node.js 20 o superior. `npx` descarga el paquete la primera vez.

## Instalación

Usa los mismos bloques de arriba:

- **Claude Code:** `claude mcp add spainfacts --scope user -- npx -y spainfacts-mcp`
- **Codex:** `[mcp_servers.spainfacts]` en `~/.codex/config.toml`
- **Copilot en VS Code:** `.vscode/mcp.json`, con el chat en modo Agent
- **Cursor, Copilot CLI, Gemini CLI y Claude Desktop:** el bloque `mcpServers`

En Windows, si el cliente no encuentra `npx`, pon `"command": "cmd"` y `"args": ["/c", "npx", "-y", "spainfacts-mcp"]`.

Reinicia el cliente y pregunta, por ejemplo: «¿cuántos empleados públicos hay por habitante en cada comunidad?».

## Datos

Descarga el catálogo y solo los parquets de las tablas que use, y los guarda en `~/.cache/spainfacts-mcp` (o en `SPAINFACTS_CACHE`). Las rutas llevan un hash del contenido: cuando cambian los datos, baja la versión nueva.

La sesión conserva una instantánea coherente. Llama a `actualizar_datos` para comprobar una publicación nueva sin reiniciar. Cada resultado identifica la instantánea, la publicación y el SQL. Límites: 512 MB de DuckDB, dos hilos, 15 segundos por consulta y 256 MB por descarga de parquet.

### INE en directo (opcional)

Instala el [MCP oficial del INE](https://github.com/es-ine/mcp) y configura `SPAINFACTS_INE_COMMAND` con la ruta absoluta de su ejecutable `ine-mcp`. `SPAINFACTS_INE_ARGS` acepta un array JSON de argumentos (por defecto `[]`). SpainFacts añade sus cinco herramientas oficiales, conservando el flujo operación → tabla → variables → valores → datos y la procedencia de cada respuesta. El servidor oficial valida los filtros.

Las respuestas de `consultar_sql` son datos publicados; las de `ine_select_*` son consultas en directo al INE. La federación es opcional, local al cliente MCP; no instala un backend público para el chat web. Sin esa variable no se arranca ningún proceso INE.

Para tener siempre la última versión del servidor, pon `spainfacts-mcp@latest` en la configuración. Si el catálogo publicado cambia a un formato que tu versión no entiende, el servidor se para y te pide actualizar.

## Desarrollo (desde el repositorio)

```bash
cd tools/mcp && npm install
claude mcp add spainfacts -- node "$PWD/servidor.mjs"
node prueba.mjs            # datos publicados
node prueba.mjs --local    # datos del repositorio (tras npm run sources y node tools/chat/catalogo.mjs)
```

- Las herramientas son las mismas del chat de la web y viven en `src/lib/chat/herramientas.js`. Al empaquetar (`npm pack` o `npm publish`), `copiar-herramientas.mjs` copia ese fichero a `lib/` y lo borra después.
- Si cambias el catálogo de forma incompatible (quitar o renombrar campos), sube `FORMATO_CATALOGO` en `herramientas.js` y publica una versión nueva del paquete.
- Para publicar: sube `version` en `package.json` y ejecuta `npm publish` desde `tools/mcp`, con una cuenta de npm que tenga activada la verificación en dos pasos.

## Licencia

Código: MIT. Datos: cada fuente oficial mantiene sus condiciones de uso; consulta [spainfacts.org/fuentes](https://spainfacts.org/fuentes).
