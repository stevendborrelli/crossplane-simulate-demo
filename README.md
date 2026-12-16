# crossplane-simulate demo

Demonstrates the [crossplane-simulate](https://github.com/stevendborrelli/crossplane-simulate-action)
GitHub Action, which previews what applying Crossplane changes would do and
posts the result to the pull request, like `terraform plan`.

Everything runs on the GitHub runner, without cloud credentials: the
resources are [provider-nop](https://github.com/crossplane-contrib/provider-nop)
`NopResource`s, which act like managed resources but create nothing.

## How it works

On every pull request, [the workflow](.github/workflows/simulate.yml):

1. Creates a kind cluster and installs Crossplane.
2. Applies the **base branch** with [`hack/apply-live.sh`](hack/apply-live.sh)
   and waits for it to become ready. That's the "live" state.
3. Simulates the pull request's files against it, and comments on the pull
   request when they would change something:

| Step | Command | Files | Output |
|---|---|---|---|
| Managed resources | `crossplane resource simulate` | `managed/` | `plan` |
| Apps | `crossplane xr simulate` | `apps/` | `plan` |
| Compositions | `crossplane composition simulate` | `platform/composition.yaml` | `diff` |

## What's here

| Path | Contents |
|---|---|
| `platform/` | provider-nop, function-go-templating and function-auto-ready; the `App` XRD; and its Composition, which gives each app a database, a bucket and, optionally, a cache |
| `apps/` | Two `App`s: `team-a/checkout` and `team-b/search` |
| `managed/` | Standalone `NopResource`s: a queue and a DNS zone |

## Demo pull requests

See the [pull requests](../../pulls) for each command and output format in
action.
