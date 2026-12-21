import { Inject, Injectable } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { callWithPolicy } from '../call-policy';
import { ProviderHttpError } from '../http-error';
import {
  type SpeechLang,
  type TextToSpeechProvider,
  type VoiceAgentKind,
  type VoiceAgentProvider,
} from './speech.provider';

/**
 * ElevenLabs text-to-speech (natural human voice), MP3 output. One multilingual voice
 * reads Hindi and English; ELEVENLABS_VOICE_ID_HI can give Hindi its own voice.
 */
@Injectable()
export class ElevenLabsTextToSpeechAdapter implements TextToSpeechProvider {
  private readonly cfg: AppConfig['ai']['elevenlabs'] & { apiKey: string; voiceId: string };

  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    const c = config.ai.elevenlabs;
    if (!c.apiKey || !c.voiceId)
      throw new Error('ELEVENLABS_API_KEY and ELEVENLABS_VOICE_ID must be configured');
    this.cfg = { ...c, apiKey: c.apiKey, voiceId: c.voiceId };
  }

  async synthesize(text: string, lang: SpeechLang): Promise<Buffer> {
    const voice = lang === 'hi' ? (this.cfg.voiceIdHi ?? this.cfg.voiceId) : this.cfg.voiceId;
    return callWithPolicy('elevenlabs-tts', async () => {
      const res = await fetch(
        `https://api.elevenlabs.io/v1/text-to-speech/${encodeURIComponent(voice)}?output_format=mp3_44100_128`,
        {
          method: 'POST',
          headers: {
            'content-type': 'application/json',
            accept: 'audio/mpeg',
            'xi-api-key': this.cfg.apiKey,
          },
          body: JSON.stringify({
            text,
            model_id: this.cfg.model,
            voice_settings: { stability: 0.5, similarity_boost: 0.75 },
          }),
        },
      );
      if (!res.ok) {
        const msg = await res.text().catch(() => '');
        throw new ProviderHttpError('elevenlabs-tts', res.status, msg.slice(0, 300));
      }
      return Buffer.from(await res.arrayBuffer());
    });
  }
}

/** Conversation tokens for the ElevenLabs voice agent; the API key never reaches the app. */
export class ElevenLabsVoiceAgentAdapter implements VoiceAgentProvider {
  constructor(
    private readonly apiKey: string,
    private readonly agentIds: Partial<Record<VoiceAgentKind, string>>,
  ) {}

  conversationToken(
    agent: VoiceAgentKind = 'guide',
  ): Promise<{ token: string; agentId: string } | null> {
    const agentId = this.agentIds[agent];
    if (!agentId) return Promise.resolve(null);
    return callWithPolicy('elevenlabs-agent', async () => {
      const res = await fetch(
        `https://api.elevenlabs.io/v1/convai/conversation/token?agent_id=${encodeURIComponent(agentId)}`,
        { headers: { 'xi-api-key': this.apiKey } },
      );
      if (!res.ok) {
        const msg = await res.text().catch(() => '');
        throw new ProviderHttpError('elevenlabs-agent', res.status, msg.slice(0, 300));
      }
      const body = (await res.json()) as { token?: unknown };
      if (typeof body.token !== 'string') {
        throw new ProviderHttpError('elevenlabs-agent', 502, 'no token in response');
      }
      return { token: body.token, agentId };
    });
  }
}
