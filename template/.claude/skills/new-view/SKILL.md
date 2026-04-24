---
name: new-view
description: Create a new Django view with HTMX patterns, template, URL, and tests. Follows {{PROJECT_SLUG}} conventions.
user-invokable: true
argument-hint: "<app_name> <view_name> [--type=public|dashboard|api]"
---

# Add a New Django View

## Input
Parse `$ARGUMENTS` for app, view name, and optional `--type` (default: `public`).

## Step 1: View

Add to `apps/<app_name>/views.py`:

```python
from django.views.generic import TemplateView, ListView, DetailView, FormView
from django.contrib.auth.mixins import LoginRequiredMixin

class <ViewName>View(TemplateView):  # or LoginRequired + appropriate generic
    template_name = "<app_name>/<view_name>.html"

    def get_context_data(self, **kwargs):
        ctx = super().get_context_data(**kwargs)
        # Add context here
        return ctx
```

Type → mixin guide:
- `public` → plain generic view
- `dashboard` → `LoginRequiredMixin` + scope queryset to `request.user`
- `api` → return `JsonResponse` or use DRF `APIView`

## Step 2: URL

Add to `apps/<app_name>/urls.py`:

```python
from django.urls import path
from . import views

app_name = "<app_name>"

urlpatterns = [
    path("<slug>/", views.<ViewName>View.as_view(), name="<view_name>"),
]
```

## Step 3: Template

Create `apps/<app_name>/templates/<app_name>/<view_name>.html`:

```html
{% extends "base.html" %}
{% block content %}
  <!-- Use design tokens from CLAUDE.md. Mobile-first. -->
{% endblock %}
```

For HTMX partial: create `_<view_name>_partial.html` and target via `hx-target`.

## Step 4: Tests

Create `tests/<app_name>/test_views.py`:

```python
import pytest
from django.urls import reverse

@pytest.mark.django_db
class TestViewName:
    def test_get_returns_200(self, client):
        url = reverse("<app_name>:<view_name>")
        assert client.get(url).status_code == 200

    def test_template_used(self, client):
        url = reverse("<app_name>:<view_name>")
        response = client.get(url)
        assert "<app_name>/<view_name>.html" in [t.name for t in response.templates]

    # Auth required (dashboard type):
    def test_login_required(self, client):
        url = reverse("<app_name>:<view_name>")
        response = client.get(url)
        assert response.status_code == 302

    # Scope (dashboard):
    def test_scoped_to_user(self, client, django_user_model):
        ...
```

Minimum 5 tests: success, auth, scope, form handling, edge case.

## Step 5: Verify

```bash
make test ARGS="-k test_<view_name>"
make lint
make manage CMD="check"
```
