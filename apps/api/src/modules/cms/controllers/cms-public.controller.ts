import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../../core/auth';
import {
  CmsListQuery,
  JobListResponse,
  JobResponse,
  PostListResponse,
  PostResponse,
} from '../dto/cms.dto';
import { CmsService } from '../services/cms.service';

@ApiTags('cms')
@Public()
@Controller('cms')
export class CmsPublicController {
  constructor(private readonly cms: CmsService) {}

  @Get('jobs')
  @ApiOperation({ summary: 'Published job openings for the website careers page' })
  @ApiOkResponse({ type: JobListResponse })
  jobs(@Query() q: CmsListQuery): Promise<JobListResponse> {
    return this.cms.listJobs(q, true);
  }

  @Get('jobs/:slug')
  @ApiOkResponse({ type: JobResponse })
  job(@Param('slug') slug: string): Promise<JobResponse> {
    return this.cms.job(slug, true);
  }

  @Get('posts')
  @ApiOperation({ summary: 'Published blog posts, newest first (filter by tag or search)' })
  @ApiOkResponse({ type: PostListResponse })
  posts(@Query() q: CmsListQuery): Promise<PostListResponse> {
    return this.cms.listPosts(q, true);
  }

  @Get('posts/:slug')
  @ApiOkResponse({ type: PostResponse })
  post(@Param('slug') slug: string): Promise<PostResponse> {
    return this.cms.post(slug, true);
  }
}
