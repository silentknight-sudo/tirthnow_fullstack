import { loadConfig } from '../../config';
import { resetCircuits } from '../call-policy';
import { ElevenLabsTextToSpeechAdapter } from '../speech/elevenlabs.adapter';

const base = {
  DATABASE_URL: 'postgresql://u:p@localhost:5432/db',
  REDIS_URL: 'redis://localhost:6379',
  JWT_ACCESS_SECRET: 'x'.repeat(40),
  DATA_ENCRYPTION_KEY: Buffer.alloc(32, 2).toString('base64'),
};

describe('ElevenLabsTextToSpeechAdapter', () => {
  afterEach(() => {
    jest.restoreAllMocks();
    resetCircuits();
  });

  it('needs a key and a voice', () => {
    const config = loadConfig({ ...base, TTS_PROVIDER: 'elevenlabs' });
    expect(() => new ElevenLabsTextToSpeechAdapter(config)).toThrow(/ELEVENLABS/);
  });

  it('posts the text with the Hindi voice and returns the MP3 bytes', async () => {
    const config = loadConfig({
      ...base,
      TTS_PROVIDER: 'elevenlabs',
      ELEVENLABS_API_KEY: 'k',
      ELEVENLABS_VOICE_ID: 'voice-en',
      ELEVENLABS_VOICE_ID_HI: 'voice-hi',
    });
    const spy = jest
      .spyOn(global, 'fetch')
      .mockResolvedValueOnce(new Response(Buffer.from([1, 2, 3]), { status: 200 }));
    const mp3 = await new ElevenLabsTextToSpeechAdapter(config).synthesize('राधे राधे', 'hi');
    expect([...mp3]).toEqual([1, 2, 3]);
    const [url, init] = spy.mock.calls[0] as [string, RequestInit];
    expect(url).toContain('/v1/text-to-speech/voice-hi');
    expect((init.headers as Record<string, string>)['xi-api-key']).toBe('k');
    expect(JSON.parse(init.body as string)).toMatchObject({
      text: 'राधे राधे',
      model_id: 'eleven_multilingual_v2',
    });
  });
});
