# csoai-w3c-tdm-rights-mcp: SSRF in two tools (no scheme/host validation)

- **Product:** csoai-w3c-tdm-rights-mcp (repository renamed from
  `CSOAI-ORG/meok-w3c-tdm-rights-mcp`) —
  <https://github.com/Council-of-AI-CSOAI-org/csoai-w3c-tdm-rights-mcp>
- **Affected:** commit `dd092b1f7e1992935512616dae04f9c075363a25` (HEAD snapshot)
- **Class:** Server-Side Request Forgery (CWE-918)
- **Suggested CVSS 3.1:** `AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N` (6.5)
- **Status:** no public advisory yet
- **Runnable PoC:** [poc.py](poc.py) ([output](output.txt))

## Summary

Two tools fetch user-supplied URLs without any scheme or host validation, so a
client can make the server request loopback or internal addresses.

## Root cause

- `scan_url_for_reservation(url)` calls `urllib.request.urlopen(req)` at
  `server.py:234`, `:245` and `:259` with the caller-supplied URL.
- `check_robots_txt(domain)` treats a value starting with `http` as a full URL
  and fetches `domain + "/robots.txt"` with `urllib.request.urlopen` at
  `server.py:326`.

Neither path validates the scheme, the host, or the resolved address.

## Reproduction

1. Start a local HTTP listener on `127.0.0.1:8000` that returns any body.
2. Call `scan_url_for_reservation`:

```json
{"url":"http://127.0.0.1:8000/scan"}
```

3. Call `check_robots_txt`:

```json
{"domain":"http://127.0.0.1:8000/site"}
```

   (the server requests `/site/robots.txt`)

4. Observe: the listener receives both requests.

## Impact

SSRF — the MCP server can be used to reach loopback and internal HTTP services.
The responses are processed by the tool and may be returned to the caller.

## Suggested fix

Allow only `https`, resolve the host and reject private/reserved addresses, and
disable redirects or re-validate each redirect target.

