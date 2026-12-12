# AI GRC Lab

Govern an AI system, attack it, and prove its controls with code.

**Status:** skeleton only. Nothing below has been built or tested yet.

| Folder | Holds |
|---|---|
| `governance/` | Charter, use policy, system inventory, impact assessments, risk register |
| `security/` | Threat model, test configurations, findings |
| `engineering/` | Policy-as-code rules, evidence collectors, OSCAL files |
| `infra/` | Lab setup scripts |
| `docs/` | Architecture and how to reproduce it |

System under test: a locally hosted assistant (Ollama and Open WebUI), with access
controlled by a fictional directory and logs sent to Wazuh.

## Scope

A self-built lab about a fictional organization, using mock data. It is not a
certification, an audit or a client engagement. No employer or customer data is used.

## How it is built

Claude is used as a working partner for drafting and review. Results are reported
only after they have been run in the lab.

## Before committing

Enable the secret check once per clone: `git config core.hooksPath .githooks`
