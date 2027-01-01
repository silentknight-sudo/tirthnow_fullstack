import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { AuditService } from '../../../core/audit';
import { type AuthPrincipal, CurrentUser, Roles } from '../../../core/auth';
import {
  CmsListQuery,
  JobDto,
  JobListResponse,
  JobPatchDto,
  JobResponse,
  PostDto,
  PostListResponse,
  PostPatchDto,
  PostResponse,
} from '../dto/cms.dto';
import { CmsService } from '../services/cms.service';

const UUID = new ParseUUIDPipe();

@ApiTags('admin')
@ApiBearerAuth()
@Roles('admin')
@Controller('admin/cms')
export class CmsAdminController {
  constructor(
    private readonly cms: CmsService,
    private readonly audit: AuditService,
  ) {}

  @Get('jobs')
  @ApiOkResponse({ type: JobListResponse })
  jobs(@Query() q: CmsListQuery): Promise<JobListResponse> {
    return this.cms.listJobs(q, false);
  }

  @Get('jobs/:id')
  @ApiOkResponse({ type: JobResponse })
  job(@Param('id', UUID) id: string): Promise<JobResponse> {
    return this.cms.job(id, false);
  }

  @Post('jobs')
  @ApiOkResponse({ type: JobResponse })
  async createJob(@CurrentUser() u: AuthPrincipal, @Body() dto: JobDto): Promise<JobResponse> {
    const row = await this.cms.createJob(dto);
    await this.audit.record({
      actor: u,
      action: 'job.create',
      entityType: 'job',
      entityId: row.id,
      after: { title: row.title, status: row.status },
    });
    return row;
  }

  @Patch('jobs/:id')
  @ApiOkResponse({ type: JobResponse })
  async updateJob(
    @CurrentUser() u: AuthPrincipal,
    @Param('id', UUID) id: string,
    @Body() dto: JobPatchDto,
  ): Promise<JobResponse> {
    const row = await this.cms.updateJob(id, dto);
    await this.audit.record({
      actor: u,
      action: 'job.update',
      entityType: 'job',
      entityId: id,
      after: { status: row.status },
    });
    return row;
  }

  @Delete('jobs/:id')
  @HttpCode(204)
  async deleteJob(@CurrentUser() u: AuthPrincipal, @Param('id', UUID) id: string): Promise<void> {
    await this.cms.deleteJob(id);
    await this.audit.record({ actor: u, action: 'job.delete', entityType: 'job', entityId: id });
  }

  @Get('posts')
  @ApiOkResponse({ type: PostListResponse })
  posts(@Query() q: CmsListQuery): Promise<PostListResponse> {
    return this.cms.listPosts(q, false);
  }

  @Get('posts/:id')
  @ApiOkResponse({ type: PostResponse })
  post(@Param('id', UUID) id: string): Promise<PostResponse> {
    return this.cms.post(id, false);
  }

  @Post('posts')
  @ApiOkResponse({ type: PostResponse })
  async createPost(@CurrentUser() u: AuthPrincipal, @Body() dto: PostDto): Promise<PostResponse> {
    const row = await this.cms.createPost(dto);
    await this.audit.record({
      actor: u,
      action: 'post.create',
      entityType: 'blog_post',
      entityId: row.id,
      after: { title: row.title, status: row.status },
    });
    return row;
  }

  @Patch('posts/:id')
  @ApiOkResponse({ type: PostResponse })
  async updatePost(
    @CurrentUser() u: AuthPrincipal,
    @Param('id', UUID) id: string,
    @Body() dto: PostPatchDto,
  ): Promise<PostResponse> {
    const row = await this.cms.updatePost(id, dto);
    await this.audit.record({
      actor: u,
      action: 'post.update',
      entityType: 'blog_post',
      entityId: id,
      after: { status: row.status },
    });
    return row;
  }

  @Delete('posts/:id')
  @HttpCode(204)
  async deletePost(@CurrentUser() u: AuthPrincipal, @Param('id', UUID) id: string): Promise<void> {
    await this.cms.deletePost(id);
    await this.audit.record({
      actor: u,
      action: 'post.delete',
      entityType: 'blog_post',
      entityId: id,
    });
  }
}
