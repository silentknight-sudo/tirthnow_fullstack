import { bearer, createTestApp, resetState, signInMobile, type TestApp } from './helpers';

describe('rewards wallet', () => {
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

  const me = async (token: string) =>
    (
      await t.http
        .get('/v1/rewards/me')
        .set(...bearer(token))
        .expect(200)
    ).body as {
      balance: number;
      referralCode: string;
      checkedInToday: boolean;
      streak: number;
      canApplyReferral: boolean;
      invitedCount: number;
      transactions: { kind: string; coins: number }[];
    };

  it('gives the welcome bonus once and one check-in per day', async () => {
    const a = await signInMobile(t, 'wallet-a', '+919833330001');
    const first = await me(a.token);
    expect(first.balance).toBe(50);
    expect(first.referralCode).toMatch(/^[A-Z2-9]{7}$/);
    expect((await me(a.token)).balance).toBe(50);

    const ci = await t.http
      .post('/v1/rewards/check-in')
      .set(...bearer(a.token))
      .expect(200);
    expect(ci.body).toMatchObject({ balance: 55, checkedInToday: true, streak: 1 });
    await t.http
      .post('/v1/rewards/check-in')
      .set(...bearer(a.token))
      .expect(409);
    expect((await me(a.token)).transactions.map((x) => x.kind)).toEqual([
      'daily_checkin',
      'signup_bonus',
    ]);
  });

  it('rewards both sides of a referral once, and refuses own or repeated codes', async () => {
    const inviter = await signInMobile(t, 'wallet-inv', '+919833330002');
    const friend = await signInMobile(t, 'wallet-new', '+919833330003');
    const code = (await me(inviter.token)).referralCode;
    const own = (await me(friend.token)).referralCode;

    await t.http
      .post('/v1/rewards/referral')
      .set(...bearer(friend.token))
      .send({ code: own })
      .expect(400);
    await t.http
      .post('/v1/rewards/referral')
      .set(...bearer(friend.token))
      .send({ code: 'NOPE123' })
      .expect(400);
    const ok = await t.http
      .post('/v1/rewards/referral')
      .set(...bearer(friend.token))
      .send({ code: code.toLowerCase() })
      .expect(200);
    expect(ok.body).toMatchObject({ balance: 100, canApplyReferral: false });
    await t.http
      .post('/v1/rewards/referral')
      .set(...bearer(friend.token))
      .send({ code })
      .expect(409);
    expect(await me(inviter.token)).toMatchObject({ balance: 150, invitedCount: 1 });
  });
});
