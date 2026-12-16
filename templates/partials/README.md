Put partial HTML snippets here and reference them from `login_partials` in terraform.tfvars, e.g.

```hcl
login_partials = {
  login_id = {
    prompt = "login-id"
    screen = "login-id"
    insertion_points = {
      form_content_end = "login-id_form_content_end.html"
    }
  }
}
```

Prompts that support partials: login, login-id, login-password, login-passwordless,
signup, signup-id, signup-password, customized-consent, passkeys.
Insertion points: form_content_start, form_content_end, form_footer_start,
form_footer_end, secondary_actions_start, secondary_actions_end.
