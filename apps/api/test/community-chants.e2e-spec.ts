import { bearer, createTestApp, resetState, signInMobile, type TestApp } from './helpers';

describe('community chant counter', () => {
  let t: TestApp;

  beforeAll(async () => {
    t = await createTestApp();
  });
  beforeEach(async () => {
    await resetState(t);
  });
  afterAll(async () => {
    await t.close();
  });

  it('adds chants in batches to a shared total', async () => {
    const empty = await t.http.get('/v1/chants/community').expect(200);
    expect(empty.body).toEqual([
      { key: 'radhe', total: 0, goal: 1_000_000 },
      { key: 'ram', total: 0, goal: 1_000_000 },
    ]);
    const a = await signInMobile(t, 'chanter-a', '+919833320001');
    const b = await signInMobile(t, 'chanter-b', '+919833320002');
    await t.http.post('/v1/chants/community/ram').send({ count: 5 }).expect(401);
    await t.http
      .post('/v1/chants/community/ram')
      .set(...bearer(a.token))
      .send({ count: 108 })
      .expect(200);
    const r = await t.http
      .post('/v1/chants/community/ram')
      .set(...bearer(b.token))
      .send({ count: 12 })
      .expect(200);
    expect(r.body).toEqual({ total: 120 });
    await t.http
      .post('/v1/chants/community/ram')
      .set(...bearer(a.token))
      .send({ count: 501 })
      .expect(400);
    await t.http
      .post('/v1/chants/community/shyam')
      .set(...bearer(a.token))
      .send({ count: 1 })
      .expect(400);
    const after = await t.http.get('/v1/chants/community').expect(200);
    expect(after.body[1]).toEqual({ key: 'ram', total: 120, goal: 1_000_000 });
  });
});
