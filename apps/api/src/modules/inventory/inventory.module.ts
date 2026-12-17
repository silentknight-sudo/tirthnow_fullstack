import { Module } from '@nestjs/common';
import { CatalogModule } from '../catalog';
import { FilesModule } from '../files';
import { VendorsModule } from '../vendors';
import { InventoryController } from './controllers/inventory.controller';
import { StoreController, VendorStoreController } from './controllers/store.controller';
import { SankalpController, VendorSankalpController } from './controllers/sankalp.controller';
import { VendorInventoryController } from './controllers/vendor-inventory.controller';
import { InventoryFacade } from './inventory.facade';
import { CabsService } from './services/cabs.service';
import { ExperiencesService } from './services/experiences.service';
import { HotelsService } from './services/hotels.service';
import { InventorySearchSource } from './services/inventory-search';
import { RestaurantsService } from './services/restaurants.service';
import { RoomInventoryService } from './services/room-inventory.service';
import { SankalpService } from './services/sankalp.service';
import { StoreService } from './services/store.service';

@Module({
  imports: [VendorsModule, CatalogModule, FilesModule],
  controllers: [
    InventoryController,
    VendorInventoryController,
    StoreController,
    VendorStoreController,
    SankalpController,
    VendorSankalpController,
  ],
  providers: [
    HotelsService,
    RoomInventoryService,
    StoreService,
    SankalpService,
    CabsService,
    RestaurantsService,
    ExperiencesService,
    InventorySearchSource,
    InventoryFacade,
  ],
  exports: [InventoryFacade],
})
export class InventoryModule {}
