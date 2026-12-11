import { MessagesAdminController } from './messages-admin.controller';
import { Module } from '@nestjs/common';
import { CatalogModule } from '../catalog';
import { IdentityModule } from '../identity';
import { OrdersModule } from '../orders';
import { VendorsModule } from '../vendors';
import { DomainNotificationsListener } from './listeners/domain-notifications.listener';
import { NotificationsController } from './notifications.controller';
import { NotificationsFacade } from './notifications.facade';
import { TemplatesAdminController } from './templates-admin.controller';
import { NotificationsProcessor } from './processors/notifications.processor';
import { AartiLiveService } from './services/aarti-live.service';
import { AartiRemindersService } from './services/aarti-reminders.service';
import { BroadcastService } from './services/broadcast.service';
import { NotificationSender } from './services/notification-sender.service';
import { NotificationsService } from './services/notifications.service';
import { TemplatesService } from './services/templates.service';

@Module({
  imports: [IdentityModule, CatalogModule, OrdersModule, VendorsModule],
  controllers: [NotificationsController, TemplatesAdminController, MessagesAdminController],
  providers: [
    TemplatesService,
    BroadcastService,
    NotificationsService,
    NotificationSender,
    AartiRemindersService,
    AartiLiveService,
    DomainNotificationsListener,
    NotificationsProcessor,
    NotificationsFacade,
  ],
  exports: [NotificationsFacade, TemplatesService],
})
export class NotificationsModule {}
