export type SpeechLang = 'hi' | 'en';

export interface Transcript {
  text: string;
  /** Detected language of the speech. */
  lang: SpeechLang;
  confidence: number;
}

/** Speech-to-text for voice questions (Hindi and Indian English). */
export interface SpeechToTextProvider {
  transcribe(audio: Buffer, mimeType: string): Promise<Transcript>;
}

/** Text-to-speech for spoken answers; returns MP3. */
export interface TextToSpeechProvider {
  synthesize(text: string, lang: SpeechLang): Promise<Buffer>;
}

/** Live voice call with a hosted voice agent (ElevenLabs Conversational AI). */
export interface VoiceAgentProvider {
  /** A short-lived token the app uses to join a call, or null when the agent is off. */
  conversationToken(agent?: VoiceAgentKind): Promise<{ token: string; agentId: string } | null>;
}

/** `guide` = Tirth AI travel guide, `pandit` = AI Pandit Ji (puja, path, jyotish, palmistry). */
export type VoiceAgentKind = 'guide' | 'pandit';
export const VOICE_AGENT_KINDS: VoiceAgentKind[] = ['guide', 'pandit'];

export const VOICE_AGENT_PROVIDER = Symbol('VOICE_AGENT_PROVIDER');
export const STT_PROVIDER = Symbol('STT_PROVIDER');
export const TTS_PROVIDER = Symbol('TTS_PROVIDER');
