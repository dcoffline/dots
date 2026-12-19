# media-picker-proxy (Cloudflare Worker)

Reverse proxy for `media.hemati.com` that hides the AIOStreams picker credential
`/jellyfin/<uuid>/<blob>` (the encrypted-config token) behind the Worker's secret
env binding `PICKER_PREFIX`. Clients only ever see `media.hemati.com/...` URLs.

## Behaviour
- Paths already shaped `/jellyfin/<uuid>/...` or root assets (`/jellyfin-web/`, `/stremio/`,
  `/cdn-cgi/`, `/logo.png`, `/favicon.ico`, `/icon0.svg`, `/web-app-manifest-192x192.png`)
  are forwarded unchanged.
- Everything else gets `PICKER_PREFIX` prepended server-side.
- `Location`/`Content-Location` headers containing `/jellyfin/<uuid>/<blob>/` are reduced
  to the post-blob path (`/web/`) so neither the full nor the masked blob reaches the client.
- WebSocket upgrades pass through; streaming bodies are never buffered.

## Deploy (API, token needs Workers Scripts:Edit)
```
# 1. metadata (secret never committed — generate at deploy time from ~/.local/share/aiostreams/.env-free store)
python3 - <<'EOF'
import json
blob = open('/path/to/picker-prefix.txt').read().strip()  # full /jellyfin/<uuid>/<blob>
json.dump({
  "main_module": "worker.js",
  "compatibility_date": "2026-01-01",
  "bindings": [{"type": "secret_text", "name": "PICKER_PREFIX", "text": blob}],
  "observability": {"enabled": True},
}, open('/tmp/worker_metadata.json','w'))
EOF
curl -s -X PUT -H "Authorization: Bearer $CF_API_TOKEN" \
  -F 'metadata=@/tmp/worker_metadata.json;type=application/json' \
  -F 'worker.js=@worker.js;type=application/javascript+module' \
  "https://api.cloudflare.com/client/v4/accounts/$CF_ACCOUNT_ID/workers/scripts/media-picker-proxy"

# 2. route (takes over media.hemati.com/* ahead of the tunnel ingress fallback)
curl -s -X POST -H "Authorization: Bearer $CF_API_TOKEN" -H 'Content-Type: application/json' \
  -d '{"pattern":"media.hemati.com/*","script":"media-picker-proxy"}' \
  "https://api.cloudflare.com/client/v4/zones/$CF_ZONE_ID/workers/routes"
```

## Rollback
- Delete the Worker route: `DELETE zones/<zone>/workers/routes/<route_id>` —
  traffic falls back to the existing tunnel ingress entry
  (`media.hemati.com -> http://jellyfin:8096`, verified present 2026-12-19).
- Disable the script instead: `PUT accounts/<acct>/workers/scripts/media-picker-proxy/subdomain` / settings enabled=false.

## After config migration
Once the hosted profile is imported into self-hosted aiostreams.hemati.com and the new
picker URL is saved, update only the `PICKER_PREFIX` secret (re-run deploy with new blob)
and change `UPSTREAM` in worker.js to `https://aiostreams.hemati.com`.
