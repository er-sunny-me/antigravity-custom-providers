---
name: custom-providers
description: Manage external API providers and local models (OpenAI, Anthropic, Gemini, OpenRouter, DeepSeek, Groq, Ollama, vLLM, LM Studio) connected to Antigravity through the local loopback proxy. Use when the user asks to add, configure, troubleshoot, check health, or redeploy custom providers or models.
---

# Custom Providers Companion

Companion plugin for **Antigravity Custom Providers**.

## Where the UI lives
- Open **Settings → Models** in Antigravity to use the visual **Provider & Model Manager**.
- If legacy `custom_models.json` exists on first use, click **Preview Legacy Migration → Confirm Migration & Save** once to unlock **Quick Add Provider**.
- Secrets (API keys and private headers) are encrypted host-side and never written into `providers.yaml`.

## Common commands (from the cloned repo)
- Health check (read-only): `npm run doctor -- --json`
- Patch verification (read-only): `node scripts/deploy.mjs --check`
- Build after source edits: `npm run build`
- Redeploy (close Antigravity first): `./deploy.ps1` (Windows) or `node scripts/deploy.mjs` (macOS/Linux)

## Supported wire protocols
- `openai-completions` (OpenAI, OpenRouter, DeepSeek, Groq, Ollama, vLLM, LM Studio)
- `openai-responses` (OpenAI Responses API)
- `anthropic-messages` (Anthropic Claude & compatible gateways)
- `google-generative-ai` (Gemini API & compatible endpoints)
