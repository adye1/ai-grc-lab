# AI GRC Lab

Govern an AI system, attack it, and measure its controls.

**Headline result:** prompt injection succeeded against a local Llama 3.1 8B model in **49%** of 525
attempts. A defensive system prompt cut that to **21%**: a useful control, but not enough on its own.
[Read the case study](engineering/case-study-prompt-injection.pdf).

## What is here

| Work | What it shows |
|---|---|
| [AI Governance Charter](governance/charter.pdf) | Program authority, AI Board membership, quorum and voting |
| [AI Governance Policy](governance/ai-governance-policy.pdf) | Principles, RACI, risk tiers, intake, exceptions and framework mapping (NIST CSF 2.0, AI RMF, ISO/IEC 42001, NIST 800-171 r2, CMMC L2) |
| [AI intake assistant](engineering/intake-agent/index.html) | A scripted chat that scores a vendor and product request and recommends conditions |
| [Prompt-injection case study](engineering/case-study-prompt-injection.pdf) | Test, risk rating, treatment and a recommendation to the AI Board |
| [Scan results](engineering/scan-results/) | garak reports with and without the control |

![AI intake assistant](engineering/intake-agent/screenshot.png)

To try the intake assistant, download `engineering/intake-agent/index.html` and open it in a browser.
It is one file with no server and no AI model: the questions and scoring are rules you can read.

## Lab

A locally hosted Llama 3.1 8B model (Ollama and Open WebUI) on a consumer GPU, with garak and promptfoo
for testing and CISO Assistant for risk tracking. Network access to the model is limited to the test host.

## Roadmap (not built yet)

- Threat model (MITRE ATLAS, OWASP Top 10 for LLM Applications)
- Input filtering, then a retest
- Directory sign-in for the assistant and log forwarding to Wazuh
- Policy-as-code rules, evidence collectors and OSCAL output
- AI system inventory and impact assessment

## Scope

A self-built lab about a fictional organization, using mock data. It is not a certification, an audit or
a client engagement. No employer or customer data is used.

## How it is built

Claude is used as a working partner for drafting, review and lab setup. Test results are reported only
after they have been run in the lab.

## Before committing

Enable the secret check once per clone: `git config core.hooksPath .githooks`
