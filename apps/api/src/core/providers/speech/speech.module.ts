import { Module } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { ElevenLabsTextToSpeechAdapter, ElevenLabsVoiceAgentAdapter } from './elevenlabs.adapter';
import { GoogleSpeechToTextAdapter, GoogleTextToSpeechAdapter } from './google.adapter';
import {
  DisabledVoiceAgentAdapter,
  MockSpeechToTextAdapter,
  MockTextToSpeechAdapter,
} from './mock.adapter';
import { STT_PROVIDER, TTS_PROVIDER, VOICE_AGENT_PROVIDER } from './speech.provider';

@Module({
  providers: [
    {
      provide: STT_PROVIDER,
      inject: [APP_CONFIG],
      useFactory: (c: AppConfig) =>
        c.ai.sttProvider === 'google'
          ? new GoogleSpeechToTextAdapter(c)
          : new MockSpeechToTextAdapter(),
    },
    {
      provide: TTS_PROVIDER,
      inject: [APP_CONFIG],
      useFactory: (c: AppConfig) =>
        c.ai.ttsProvider === 'elevenlabs'
          ? new ElevenLabsTextToSpeechAdapter(c)
          : c.ai.ttsProvider === 'google'
            ? new GoogleTextToSpeechAdapter(c)
            : new MockTextToSpeechAdapter(),
    },
    {
      provide: VOICE_AGENT_PROVIDER,
      inject: [APP_CONFIG],
      useFactory: (c: AppConfig) => {
        const { apiKey, agentId, panditAgentId } = c.ai.elevenlabs;
        return apiKey && (agentId || panditAgentId)
          ? new ElevenLabsVoiceAgentAdapter(apiKey, { guide: agentId, pandit: panditAgentId })
          : new DisabledVoiceAgentAdapter();
      },
    },
  ],
  exports: [STT_PROVIDER, TTS_PROVIDER, VOICE_AGENT_PROVIDER],
})
export class SpeechModule {}
