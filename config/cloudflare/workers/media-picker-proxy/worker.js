
// media-picker-proxy — media.hemati.com reverse proxy for the AIOStreams family picker.
// Hides the /jellyfin/<uuid>/<blob> credential prefix: it lives in this Worker's secret
// env (PICKER_PREFIX), never in DNS, the client-facing URL chain, or this repo.
// Streaming passes through; WebSocket upgrades are forwarded by returning the upstream
// response. Rollback: remove the media.hemati.com/* Worker route (tunnel ingress fallback).
const UPSTREAM = "https://aiostreamsfortheweebsstable.midnightignite.me"; // swap to https://aiostreams.hemati.com after config migration

const PICKER_MOUNT_RE = /^\/jellyfin\/[^/]+\//; // already upstream-shaped (masked alias ok)

// Origin-root assets that must NOT get the picker prefix (served at upstream root).
const ROOT_PATH_RE = /^\/(jellyfin-web\/|stremio\/|cdn-cgi\/|logo\.png|favicon\.ico|icon0\.svg|web-app-manifest-192x192\.png)/;

// Reduce "/jellyfin/<uuid>/<blob>/rest" (blob full or masked) -> "/rest" for the client.
function stripPickerMount(v) {
  const idx = v.indexOf("/jellyfin/");
  if (idx === -1) return v;
  const path = v.slice(idx);
  const m = path.match(/^\/jellyfin\/[^/]+\/[^/]+(\/.*)?$/);
  if (!m) return v;
  return v.slice(0, idx) + (m[1] || "/");
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const incoming = url.pathname + url.search;

    let target;
    if (PICKER_MOUNT_RE.test(url.pathname) || ROOT_PATH_RE.test(url.pathname)) {
      target = UPSTREAM + incoming;
    } else {
      target = UPSTREAM + env.PICKER_PREFIX + incoming;
    }

    const req = new Request(target, request);
    let resp;
    try {
      resp = await fetch(req);
    } catch (err) {
      return new Response("picker proxy: upstream fetch failed: " + err, { status: 502 });
    }

    const headers = new Headers(resp.headers);
    for (const h of ["Location", "Content-Location"]) {
      const v = headers.get(h);
      if (v && v.includes("/jellyfin/")) headers.set(h, stripPickerMount(v));
    }
    headers.delete("set-cookie"); // upstream-host-scoped cookies are useless to the client

    return new Response(resp.body, {
      status: resp.status,
      statusText: resp.statusText,
      headers,
    });
  },
};
