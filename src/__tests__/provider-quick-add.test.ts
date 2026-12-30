import { describe, expect, it } from 'vitest';
import { detectProviderApi, providerIdForName } from '../providerManagerUi';

describe('one-click provider protocol hint and ID derivation', () => {
  it('infers the explicit protocol from common API link shapes', () => {
    expect(detectProviderApi('https://generativelanguage.googleapis.com/v1beta/models')).toBe('google-generative-ai');
    expect(detectProviderApi('https://example.test/v1beta/openai')).toBe('google-generative-ai');
    expect(detectProviderApi('https://api.anthropic.com/v1/messages')).toBe('anthropic-messages');
    expect(detectProviderApi('https://proxy.test/anthropic/v1/messages')).toBe('anthropic-messages');
    expect(detectProviderApi('https://api.openai.com/v1/responses')).toBe('openai-responses');
    expect(detectProviderApi('https://example.test/v1/chat/completions')).toBe('openai-completions');
    expect(detectProviderApi('https://ollama.local:11434/v1')).toBe('openai-completions');
    expect(detectProviderApi('not a url')).toBe('openai-completions');
  });

  it('derives a schema-valid, unique Provider ID from a display name', () => {
    const existing = { 'my-api': {}, 'my-api-2': {} };
    expect(providerIdForName('My API', existing)).toBe('my-api-3');
    expect(providerIdForName('中文名称', {})).toBe('custom-provider');
    expect(providerIdForName('  Deep_Seek.V2!  ', {})).toBe('deep_seek.v2');
    expect(providerIdForName('..', {})).toBe('custom-provider');
  });
});
