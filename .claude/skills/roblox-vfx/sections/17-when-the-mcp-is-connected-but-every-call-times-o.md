> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## When the MCP is connected but every call times out

Costs an hour if you have not seen it. `/health` says `pluginConnected: true`
and every tool call returns *"Studio plugin connection timeout"*.

**Applies to the third-party `robloxstudio-mcp` server: two copies are running.** The second one does not enter
proxy mode as intended: `listenWithRetry(app, host, 48741, 5)` succeeds on
**48742**, so it believes it is primary and never promotes. Meanwhile the Studio
plugin only ever polls **48741**. Your tools talk to one server; the plugin
talks to the other, and neither reports anything wrong.

```bash
curl -s localhost:48741/health; curl -s localhost:48742/health
```

Two `"status":"ok"` replies with only one showing `pluginConnected: true` is the
signature. Then:

1. Kill the server holding the port the plugin is on — the one your tools are
   NOT attached to. Killing yours ends the session's MCP.
2. **A raw TCP forwarder from 48741 to your port is enough**, because the plugin
   reconnects to whatever answers on 48741.
3. **The plugin will still show as disconnected.** `GET /poll` does *not*
   register an instance — only `POST /ready` does, and the plugin sends that
   once at startup. Register it yourself, using the `instanceId` its polls
   carry:

   ```bash
   curl -X POST http://localhost:<yourport>/ready \
     -H "Content-Type: application/json" \
     -d '{"instanceId":"<from the /poll query string>","role":"edit"}'
   ```

An ESTABLISHED TCP connection and a 200 on `/poll` both look healthy while the
bridge is doing nothing. `pluginConnected` in `/health` is the only signal that
means anything.
