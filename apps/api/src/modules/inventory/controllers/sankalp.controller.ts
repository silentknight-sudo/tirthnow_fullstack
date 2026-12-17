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
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { type AuthPrincipal, CurrentUser, Public } from '../../../core/auth';
import { VendorAccessGuard, VendorPermissionRequired } from '../../vendors';
import {
  CreateSankalpMantraDto,
  SankalpCategoryResponse,
  SankalpMantraQueryDto,
  SankalpMantraResponse,
  UpdateSankalpMantraDto,
} from '../dto/sankalp.dto';
import { SankalpService } from '../services/sankalp.service';

const UUID = new ParseUUIDPipe();

@ApiTags('sankalp')
@Controller('sankalp')
export class SankalpController {
  constructor(private readonly sankalp: SankalpService) {}

  @Public()
  @Get('categories')
  @ApiOperation({ summary: 'Sankalp Seva categories (names en/hi) with active mantra counts' })
  @ApiOkResponse({ type: [SankalpCategoryResponse] })
  categories() {
    return this.sankalp.categories();
  }

  @Public()
  @Get('mantras')
  @ApiOperation({ summary: 'Active sankalp mantras of listed partners' })
  @ApiOkResponse({ type: [SankalpMantraResponse] })
  mantras(@Query() q: SankalpMantraQueryDto) {
    return this.sankalp.publicMantras(q);
  }
}

@ApiTags('vendor · sankalp')
@ApiBearerAuth()
@UseGuards(VendorAccessGuard)
@VendorPermissionRequired('listings.edit')
@Controller('vendors/:vid/sankalp-mantras')
export class VendorSankalpController {
  constructor(private readonly sankalp: SankalpService) {}

  @Get()
  @VendorPermissionRequired(null)
  @ApiOkResponse({ type: [SankalpMantraResponse] })
  list(@Param('vid', UUID) vid: string) {
    return this.sankalp.listForVendor(vid);
  }

  @Post()
  @ApiOkResponse({ type: SankalpMantraResponse })
  create(
    @CurrentUser() u: AuthPrincipal,
    @Param('vid', UUID) vid: string,
    @Body() dto: CreateSankalpMantraDto,
  ) {
    return this.sankalp.create(u, vid, dto);
  }

  @Patch(':id')
  @ApiOkResponse({ type: SankalpMantraResponse })
  update(
    @CurrentUser() u: AuthPrincipal,
    @Param('vid', UUID) vid: string,
    @Param('id', UUID) id: string,
    @Body() dto: UpdateSankalpMantraDto,
  ) {
    return this.sankalp.update(u, vid, id, dto);
  }

  @Delete(':id')
  @HttpCode(204)
  async remove(
    @CurrentUser() u: AuthPrincipal,
    @Param('vid', UUID) vid: string,
    @Param('id', UUID) id: string,
  ) {
    await this.sankalp.remove(u, vid, id);
  }
}
