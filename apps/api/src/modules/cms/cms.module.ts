import { Module } from '@nestjs/common';
import { CmsAdminController } from './controllers/cms-admin.controller';
import { CmsPublicController } from './controllers/cms-public.controller';
import { CmsService } from './services/cms.service';

/** Website content: careers (job openings) and blog posts, edited in the admin panel. */
@Module({
  controllers: [CmsPublicController, CmsAdminController],
  providers: [CmsService],
})
export class CmsModule {}
