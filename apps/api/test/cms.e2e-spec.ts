import {
  adminToken,
  bearer,
  createTestApp,
  resetState,
  signInMobile,
  type TestApp,
} from './helpers';

describe('cms: careers and blog', () => {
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

  it('admin creates jobs; only published ones are public', async () => {
    const admin = await adminToken(t);
    const job = {
      title: 'Flutter Developer',
      department: 'Engineering',
      location: 'Mathura (hybrid)',
      employmentType: 'full_time',
      summary: 'Build the TirthNow pilgrim app.',
      descriptionHtml: '<h2>Role</h2><p>Ship features</p><script>alert(1)</script>',
      applyEmail: 'careers@example.com',
    };
    const user = await signInMobile(t, 'cms-user', '+919833320101');
    await t.http
      .post('/v1/admin/cms/jobs')
      .set(...bearer(user.token))
      .send(job)
      .expect(403);
    const draft = await t.http
      .post('/v1/admin/cms/jobs')
      .set(...bearer(admin))
      .send(job)
      .expect(201);
    expect(draft.body.slug).toBe('flutter-developer');
    expect(draft.body.descriptionHtml).not.toContain('script');
    expect((await t.http.get('/v1/cms/jobs').expect(200)).body.total).toBe(0);
    await t.http.get('/v1/cms/jobs/flutter-developer').expect(404);

    await t.http
      .patch(`/v1/admin/cms/jobs/${draft.body.id}`)
      .set(...bearer(admin))
      .send({ status: 'published' })
      .expect(200);
    const list = await t.http.get('/v1/cms/jobs').expect(200);
    expect(list.body.data[0].publishedAt).toBeTruthy();
    await t.http.get('/v1/cms/jobs/flutter-developer').expect(200);
    await t.http
      .post('/v1/admin/cms/jobs')
      .set(...bearer(admin))
      .send(job)
      .expect(409);
    await t.http
      .delete(`/v1/admin/cms/jobs/${draft.body.id}`)
      .set(...bearer(admin))
      .expect(204);
    expect((await t.http.get('/v1/cms/jobs').expect(200)).body.total).toBe(0);
  });

  it('blog posts are sanitised, tagged and readable by slug', async () => {
    const admin = await adminToken(t);
    const words = Array.from({ length: 450 }, () => 'radhe').join(' ');
    const p = await t.http
      .post('/v1/admin/cms/posts')
      .set(...bearer(admin))
      .send({
        title: 'Vrindavan in Winter',
        excerpt: 'A short guide to the best darshan times.',
        contentHtml: `<p onclick="x()">${words}</p><img src="https://example.com/a.jpg" alt="a"><a href="javascript:x">bad</a>`,
        authorName: 'TirthNow Team',
        tags: ['vrindavan', 'guide'],
        status: 'published',
      })
      .expect(201);
    expect(p.body.readMinutes).toBe(2);
    expect(p.body.contentHtml).not.toContain('onclick');
    expect(p.body.contentHtml).not.toContain('javascript');
    const byTag = await t.http.get('/v1/cms/posts?tag=guide').expect(200);
    expect(byTag.body.total).toBe(1);
    const one = await t.http.get('/v1/cms/posts/vrindavan-in-winter').expect(200);
    expect(one.body.title).toBe('Vrindavan in Winter');
    await t.http
      .patch(`/v1/admin/cms/posts/${p.body.id}`)
      .set(...bearer(admin))
      .send({ status: 'archived' })
      .expect(200);
    await t.http.get('/v1/cms/posts/vrindavan-in-winter').expect(404);
  });
});
