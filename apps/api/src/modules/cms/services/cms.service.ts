import { Injectable } from '@nestjs/common';
import { type BlogPost, type CmsStatus, type JobOpening, Prisma } from '@prisma/client';
import { AppException } from '../../../core/http';
import { PrismaService } from '../../../core/prisma';
import type { CmsListQuery, JobDto, JobPatchDto, PostDto, PostPatchDto } from '../dto/cms.dto';
import { cleanHtml, readMinutes, slugify } from './sanitize';

const opt = <T>(v: T | undefined): T | null => v ?? null;

/** Plain copies of the DTO fields (Prisma ignores undefined ones on update). */
const jobFields = (d: JobPatchDto) => ({
  title: d.title,
  slug: d.slug,
  department: d.department,
  location: d.location,
  employmentType: d.employmentType,
  experience: d.experience,
  salaryRange: d.salaryRange,
  summary: d.summary,
  applyEmail: d.applyEmail,
  applyUrl: d.applyUrl,
  status: d.status,
});
const postFields = (d: PostPatchDto) => ({
  title: d.title,
  slug: d.slug,
  excerpt: d.excerpt,
  coverImageUrl: d.coverImageUrl,
  authorName: d.authorName,
  tags: d.tags,
  language: d.language,
  seoTitle: d.seoTitle,
  seoDescription: d.seoDescription,
  status: d.status,
});

@Injectable()
export class CmsService {
  constructor(private readonly prisma: PrismaService) {}

  // ---- jobs ----
  async listJobs(
    q: CmsListQuery,
    publicOnly: boolean,
  ): Promise<{ data: JobOpening[]; total: number }> {
    const where: Prisma.JobOpeningWhereInput = {
      status: publicOnly ? 'published' : q.status,
      ...(q.q
        ? {
            OR: [
              { title: { contains: q.q, mode: 'insensitive' } },
              { department: { contains: q.q, mode: 'insensitive' } },
              { location: { contains: q.q, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const [data, total] = await Promise.all([
      this.prisma.jobOpening.findMany({
        where,
        orderBy: [{ publishedAt: { sort: 'desc', nulls: 'first' } }, { createdAt: 'desc' }],
        take: q.limit ?? 50,
        skip: q.offset ?? 0,
      }),
      this.prisma.jobOpening.count({ where }),
    ]);
    return { data, total };
  }

  async job(idOrSlug: string, publicOnly: boolean): Promise<JobOpening> {
    const row = await this.prisma.jobOpening.findFirst({ where: this.key(idOrSlug, publicOnly) });
    if (!row) throw AppException.notFound('Job not found');
    return row;
  }

  createJob(dto: JobDto): Promise<JobOpening> {
    const status = dto.status ?? 'draft';
    return this.unique(() =>
      this.prisma.jobOpening.create({
        data: {
          ...jobFields(dto),
          title: dto.title,
          department: dto.department,
          location: dto.location,
          employmentType: dto.employmentType,
          summary: dto.summary,
          slug: dto.slug ?? slugify(dto.title),
          experience: opt(dto.experience),
          salaryRange: opt(dto.salaryRange),
          applyEmail: opt(dto.applyEmail),
          applyUrl: opt(dto.applyUrl),
          descriptionHtml: cleanHtml(dto.descriptionHtml),
          status,
          publishedAt: status === 'published' ? new Date() : null,
        },
      }),
    );
  }

  async updateJob(id: string, dto: JobPatchDto): Promise<JobOpening> {
    const before = await this.job(id, false);
    return this.unique(() =>
      this.prisma.jobOpening.update({
        where: { id: before.id },
        data: {
          ...jobFields(dto),
          ...(dto.descriptionHtml !== undefined
            ? { descriptionHtml: cleanHtml(dto.descriptionHtml) }
            : {}),
          ...this.publishStamp(before.status, before.publishedAt, dto.status),
        },
      }),
    );
  }

  async deleteJob(id: string): Promise<void> {
    const row = await this.job(id, false);
    await this.prisma.jobOpening.delete({ where: { id: row.id } });
  }

  // ---- posts ----
  async listPosts(
    q: CmsListQuery,
    publicOnly: boolean,
  ): Promise<{ data: BlogPost[]; total: number }> {
    const where: Prisma.BlogPostWhereInput = {
      status: publicOnly ? 'published' : q.status,
      ...(q.tag ? { tags: { has: q.tag } } : {}),
      ...(q.q
        ? {
            OR: [
              { title: { contains: q.q, mode: 'insensitive' } },
              { excerpt: { contains: q.q, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const [data, total] = await Promise.all([
      this.prisma.blogPost.findMany({
        where,
        orderBy: [{ publishedAt: { sort: 'desc', nulls: 'first' } }, { createdAt: 'desc' }],
        take: q.limit ?? 20,
        skip: q.offset ?? 0,
      }),
      this.prisma.blogPost.count({ where }),
    ]);
    return { data, total };
  }

  async post(idOrSlug: string, publicOnly: boolean): Promise<BlogPost> {
    const row = await this.prisma.blogPost.findFirst({ where: this.key(idOrSlug, publicOnly) });
    if (!row) throw AppException.notFound('Post not found');
    return row;
  }

  createPost(dto: PostDto): Promise<BlogPost> {
    const status = dto.status ?? 'draft';
    const html = cleanHtml(dto.contentHtml);
    return this.unique(() =>
      this.prisma.blogPost.create({
        data: {
          ...postFields(dto),
          title: dto.title,
          excerpt: dto.excerpt,
          authorName: dto.authorName,
          slug: dto.slug ?? slugify(dto.title),
          contentHtml: html,
          readMinutes: readMinutes(html),
          coverImageUrl: opt(dto.coverImageUrl),
          seoTitle: opt(dto.seoTitle),
          seoDescription: opt(dto.seoDescription),
          tags: dto.tags ?? [],
          status,
          publishedAt: status === 'published' ? new Date() : null,
        },
      }),
    );
  }

  async updatePost(id: string, dto: PostPatchDto): Promise<BlogPost> {
    const before = await this.post(id, false);
    const html = dto.contentHtml !== undefined ? cleanHtml(dto.contentHtml) : undefined;
    return this.unique(() =>
      this.prisma.blogPost.update({
        where: { id: before.id },
        data: {
          ...postFields(dto),
          ...(html !== undefined ? { contentHtml: html, readMinutes: readMinutes(html) } : {}),
          ...this.publishStamp(before.status, before.publishedAt, dto.status),
        },
      }),
    );
  }

  async deletePost(id: string): Promise<void> {
    const row = await this.post(id, false);
    await this.prisma.blogPost.delete({ where: { id: row.id } });
  }

  // ---- helpers ----
  private key(
    idOrSlug: string,
    publicOnly: boolean,
  ): { id?: string; slug?: string; status?: CmsStatus } {
    const isId = /^[0-9a-f-]{36}$/i.test(idOrSlug);
    return {
      ...(isId ? { id: idOrSlug } : { slug: idOrSlug }),
      ...(publicOnly ? { status: 'published' } : {}),
    };
  }

  /** First publish stamps publishedAt; later edits keep the original date. */
  private publishStamp(
    prev: CmsStatus,
    publishedAt: Date | null,
    next: CmsStatus | undefined,
  ): { publishedAt?: Date } {
    return next === 'published' && prev !== 'published' && !publishedAt
      ? { publishedAt: new Date() }
      : {};
  }

  private async unique<T>(fn: () => Promise<T>): Promise<T> {
    try {
      return await fn();
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw AppException.conflict('That slug is already used; choose another');
      }
      throw e;
    }
  }
}
