One JSON file per prompt and language, named `<prompt>.<language>.json`
(e.g. `login-id.en.json`). Every file here becomes an `auth0_prompt_custom_text`.

Example `login-id.en.json`:
```json
{ "login-id": { "title": "Welcome to XCaliber", "description": "Log in to continue" } }
```
