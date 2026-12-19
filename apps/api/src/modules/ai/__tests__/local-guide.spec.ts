import { findLocalTemples, intentOf, localAnswer, localSources } from '../services/local-guide';

describe('local India guide', () => {
  it('finds temples by name, alias and Hinglish', () => {
    expect(findLocalTemples('Tell me about Kedarnath')[0]?.name).toBe('Kedarnath Temple');
    expect(findLocalTemples('tirupati balaji kaise jaye')[0]?.name).toContain('Venkateswara');
    expect(findLocalTemples('mahakal ujjain bhasma aarti')[0]?.name).toBe('Mahakaleshwar Temple');
    expect(findLocalTemples('what is the capital of France')).toHaveLength(0);
  });

  it('answers route questions with air, train and road', () => {
    expect(intentOf('Vaishno Devi kaise pahunche?')).toBe('reach');
    const a = localAnswer('How do I reach Vaishno Devi?', 'en') ?? '';
    expect(a).toContain('By train');
    expect(a).toContain('Katra');
  });

  it('never states aarti times', () => {
    for (const s of localSources('somnath aarti time'))
      expect(s.content).not.toMatch(/\d{1,2}:\d{2}/);
  });
});
