# cloudfront-viewer-request

CloudFront Function (JS 2.0) for viewer-request events. A single template serves
the entire fleet; site-specific config is injected via `templatefile()`.

## Responsibilities (applied in order)

1. **Health check** — `/healthz` returns 200 OK unconditionally (optional).
2. **www redirect** — `Host: www.*` gets a 301 to the apex domain (enabled when `www_redirect_host` is set).
3. **Cookie gate** — visit `/<dev_access_path>?token=<secret>` once to get a 30-day HttpOnly cookie; all other requests must present that cookie. Enabled when `dev_access_secret` is set.
4. **Passthrough** — configured paths bypass all routing and rewriting.
5. **Language routing** — requests not on a language prefix are 302-redirected to `/<lang><uri>` using cookie → country → default priority. Skipped entirely in flat-mode (see below).
6. **Clean-URL rewriting** — `.html` paths get a 301 canonical redirect; extensionless paths are rewritten to `/path/index.html` for the S3 fetch.

## Flat-mode: a single-language site at the root

Pass `lang_prefixes = []` (with `default_lang = ""`) for a site that is served
at the root with no `/<lang>/` segment. Language routing is skipped and only
clean-URL / directory-index rewriting applies, so `/` resolves to
`/index.html` and `/page` to `/page/index.html`.

Flat-mode is the supported way to say "this site has no language segment".
Two spellings that look equivalent are not:

- `lang_prefixes = ["_unused"]` with `passthrough_prefixes = ["/"]` — every
  CloudFront `request.uri` begins with `/`, so the passthrough prefix matches
  **unconditionally** and returns before any rewriting. `cleanUrl` is then
  unreachable, and a site whose pages live at `<page>/index.html` 404s on
  every path except `/`.
- `lang_prefixes = []` on a release before flat-mode existed — language
  routing built `'/' + DEFAULT_LANG + uri` with an empty `DEFAULT_LANG`,
  producing `//<path>`, which matched no prefix and redirected again:
  `/` → `//` → `///` → `////`, an infinite loop.

Both are fixed by using `lang_prefixes = []` on a release that carries
flat-mode, and dropping the `["/"]` passthrough so rewriting is reached.

## Query strings on generated redirects

Every redirect this function **generates** (www, language routing, `.html`
canonicalisation) carries the request's query string forward. CloudFront
preserves a query string on requests it passes *through* to the origin, but a
response object built here has only what its `location` header says — so
building that header from `uri` alone silently drops `?a=b`.

That is not cosmetic. A hosted-checkout handoff, an OAuth callback and a
password-reset link each carry their only state in the query string; put a
language or `.html` hop in front of one and the landing page receives
nothing. Values arrive URL-decoded and are re-encoded on the way out, and a
repeated key is re-emitted once per occurrence in its original order.

Parameter order across *different* keys is **not** preserved, and nothing
should depend on it: CloudFront exposes the query string as an object whose
key order is arbitrary (measured live — `a=1&b=2` comes back `b=2&a=1`).
Query parameters are an unordered set and every consumer reads them by name,
so this is harmless; the ordering that *is* guaranteed is within one repeated
key, via `multiValue`.

The one deliberate exception is the cookie gate: the magic link does **not**
forward its own `?token=<secret>` onto the landing URL, which would leak the
shared dev secret into history, referrers and access logs.

`test/cloudfront_viewer_request_test.go` renders this template through
`templatefile()` and executes the result under `node`, so the assertions run
against the artifact CloudFront actually gets rather than the unrendered
`.tftpl`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudfront_function.viewer_request](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_function) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_allowed_v4_ips_json"></a> [allowed\_v4\_ips\_json](#input\_allowed\_v4\_ips\_json) | JSON-encoded array of allowed IPv4 addresses. Evaluated only when ip\_allowlist\_enabled is true. | `string` | `"[]"` | no |
| <a name="input_allowed_v6_hex_prefixes_json"></a> [allowed\_v6\_hex\_prefixes\_json](#input\_allowed\_v6\_hex\_prefixes\_json) | JSON-encoded array of allowed IPv6 hex prefixes. Evaluated only when ip\_allowlist\_enabled is true. | `string` | `"[]"` | no |
| <a name="input_canonicalize_html"></a> [canonicalize\_html](#input\_canonicalize\_html) | When true (default), .html URLs 301-redirect to their extensionless canonical and extensionless paths rewrite to /index.html (pretty URLs — for directory-structured sites). Set false for flat sites that serve <name>.html files directly (the .html 301 is skipped); extensionless and trailing-slash rewriting still apply so directory roots resolve to /index.html. | `bool` | `true` | no |
| <a name="input_cookie_to_prefix"></a> [cookie\_to\_prefix](#input\_cookie\_to\_prefix) | Optional map of preferred\_lang cookie values to URL language prefixes. Use when cookie values differ from URL prefixes (e.g. cookie='ja' → URL prefix='jp'). When empty, the cookie value is matched directly against lang\_prefixes. | `map(string)` | `{}` | no |
| <a name="input_country_to_lang"></a> [country\_to\_lang](#input\_country\_to\_lang) | Map of ISO 3166-1 alpha-2 country codes to language prefixes. | `map(string)` | `{}` | no |
| <a name="input_default_lang"></a> [default\_lang](#input\_default\_lang) | Language prefix used when neither cookie nor country header produces a match. | `string` | n/a | yes |
| <a name="input_dev_access_cookie_domain"></a> [dev\_access\_cookie\_domain](#input\_dev\_access\_cookie\_domain) | When non-empty, sets the Domain attribute on the dev-access cookie (e.g. '.example.com' to share the cookie across all subdomains). Leave empty to scope the cookie to the exact request host. | `string` | `""` | no |
| <a name="input_dev_access_path"></a> [dev\_access\_path](#input\_dev\_access\_path) | URI path that accepts the token query parameter and sets the dev-access cookie. Defaults to /dev-access. | `string` | `"/dev-access"` | no |
| <a name="input_dev_access_secret"></a> [dev\_access\_secret](#input\_dev\_access\_secret) | When non-empty, enables a cookie-based dev gate. Visit /<dev\_access\_path>?token=<value> once to receive a 30-day HttpOnly cookie granting access. Replaces the IP allowlist gate in dev environments. | `string` | `""` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Deployment environment (e.g. 'dev' or 'prod'). | `string` | n/a | yes |
| <a name="input_healthz_enabled"></a> [healthz\_enabled](#input\_healthz\_enabled) | When true, a /healthz request returns 200 OK immediately, bypassing all IP and language gates. | `bool` | `false` | no |
| <a name="input_ip_allowlist_enabled"></a> [ip\_allowlist\_enabled](#input\_ip\_allowlist\_enabled) | When true, requests from IPs not in the allowlist receive 403. Typically true only in dev environments. | `bool` | `false` | no |
| <a name="input_lang_prefixes"></a> [lang\_prefixes](#input\_lang\_prefixes) | Ordered list of URL language prefixes. Used for both language routing and clean-URL detection. Pass an empty list ([]) for flat-mode: a single-language site served at the root with no /<lang>/ segment — language routing is skipped and only clean-URL / directory-index rewriting applies. | `list(string)` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Base name for the CloudFront function (environment suffix is appended automatically). | `string` | n/a | yes |
| <a name="input_passthrough_exact"></a> [passthrough\_exact](#input\_passthrough\_exact) | Paths that bypass language routing. Matched as exact URI or exact-prefix (e.g. '/ask' matches '/ask' and '/ask/foo' but not '/askchat'). | `list(string)` | `[]` | no |
| <a name="input_passthrough_prefixes"></a> [passthrough\_prefixes](#input\_passthrough\_prefixes) | URI prefixes that bypass language routing. Matched via startsWith (e.g. '/api/' matches '/api/contact'). | `list(string)` | `[]` | no |
| <a name="input_www_redirect_host"></a> [www\_redirect\_host](#input\_www\_redirect\_host) | When non-empty, any request whose Host header starts with 'www.' is 301-redirected to 'https://<value><uri>'. Set to the bare apex domain (e.g. 'example.com'). Leave empty to disable. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the published CloudFront function. |
| <a name="output_name"></a> [name](#output\_name) | Name of the CloudFront function. |
<!-- END_TF_DOCS -->
