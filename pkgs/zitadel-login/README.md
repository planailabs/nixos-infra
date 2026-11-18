# Zitadel Login v2 patches

Applied in `pkgs/overlay.nix`; run by `modules/zitadel-login.nix` on logos and
webapp (service user `login-client`, IAM_LOGIN_CLIENT, PAT in
`private/<host>-login.nix`). Against `zitadel/zitadel` v4.20.2 (paths from the repo root, `apps/login/…`); for
the login package of the plan-ai nixpkgs fork's Zitadel v4.

`0001-…`: users have to accept the terms of service and privacy policy (AGB &
Datenschutzerklärung) before a sign-in completes, again whenever they change.

- The documents are what the legal settings link to (`tosLink`, `privacyLink`;
  `ansible/zitadel` sets them from `legal_tos_link`). One URL may serve both.
- A link may carry `{lang}` (or Zitadel's `{{.Lang}}`): users see the document
  in their language when it exists with the German one's content type (sites
  answering unknown paths with a 200 HTML page don't count), else the German one.
- The German documents' sha256 (of both, if they differ) is fetched at runtime and is compared
  with the user's metadata key `agb`. A user whose hash is missing or outdated
  gets `/legal`; accepting stores the current hash, as registering does.
- One checkbox accepts both, its label links both documents ("AGB und
  Datenschutzerklärung"); the register form uses the same one.
- `prompt=none` answers `consent_required`. A document that can't be fetched
  doesn't block sign-in (logged); the last fetched hash is kept.
- Env: `LEGAL_DOCUMENT_TTL_SECONDS` (300), `LEGAL_ACCEPTANCE_METADATA_KEY` (`agb`).
- The login's service user needs `IAM_LOGIN_CLIENT` (has `user.read`/`user.write`
  for the metadata), as upstream requires anyway.
- Not covered: the device flow (its own consent page).

To change: work on the `plan-ai/legal-acceptance` branch of a zitadel checkout
(`git am` this onto the tag), `pnpm exec vitest --run` in `apps/login`, then
`git format-patch -1 -o <here>`.

## Themes

`zitadel-login-webapp` (id.webapp.agency, in the look of `the.webapp.agency`) and
`zitadel-login-plan-ai` (id.plan.ai, `plan-ai-cloud/design`) are the patched login
built with `themes/<name>.css` appended to `apps/login/src/styles/globals.scss` and
the theme's `NEXT_PUBLIC_THEME_*` (build-time, see `apps/login/THEME_CUSTOMIZATION.md`).
Hosts pick one with `services.zitadel-login.package`.

- The CSS sets the login's palette variables with `!important`, so the branding
  policy's colors are ignored by these builds; its logo still wins over the CSS
  wordmark (shown only in an empty logo row).
- webapp's Inter and Poppins come from fontsource on npm into `public/fonts`;
  plan.ai uses the system font stack, as its design does.
- To try one: append the CSS in a checkout, `next dev` with the theme's env and
  `ZITADEL_API_URL`, `CUSTOM_REQUEST_HEADERS` and the PAT of the instance.
