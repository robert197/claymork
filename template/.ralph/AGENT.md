# {{PROJECT_SLUG}} — Build & Test Commands

## Development (all via Docker)
- Start services: `make up`
- Stop services: `make down`
- Django migrations: `make migrate`
- Create migrations: `make makemigrations`
- Django shell: `make shell`
- DB shell: `make dbshell`
- Create superuser: `make createsuperuser`
- Load seed data: `make seed`
- Tail logs: `make logs`
- Run any manage.py: `make manage CMD="<command>"`

## Testing
- Full test suite: `make test`
- Specific test: `make test ARGS="-k test_name"`
- E2E tests: `make e2e`
- Validation suite: `make validate`
- Lint: `make lint`

## Git & GitHub
- Repo: `{{REPO}}`
- View roadmap: `gh issue view {{ROADMAP_ISSUE}} -R {{REPO}}`
- View issue: `gh issue view <N> -R {{REPO}}`
- Close issue: `gh issue close <N> -R {{REPO}}`
- Check issue state: `gh issue view <N> -R {{REPO}} --json state -q .state`
- List open: `gh issue list -R {{REPO}} --state open --json number,title`
