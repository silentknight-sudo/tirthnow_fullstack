import { Body, Controller, Get, HttpCode, Param, ParseEnumPipe, Post } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiProperty, ApiTags } from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import { IsInt, Max, Min } from 'class-validator';
import { Public } from '../../../core/auth';
import {
  COMMUNITY_CHANTS,
  CommunityChantService,
  type CommunityChantKey,
} from '../services/community-chant.service';

export class CommunityChantResponse {
  @ApiProperty({ enum: COMMUNITY_CHANTS }) key!: string;
  @ApiProperty() total!: number;
  @ApiProperty() goal!: number;
}

export class AddChantsDto {
  @ApiProperty({ minimum: 1, maximum: 500, description: 'Chants counted since the last sync' })
  @IsInt()
  @Min(1)
  @Max(500)
  count!: number;
}

export class AddChantsResponse {
  @ApiProperty() total!: number;
}

@ApiTags('catalog')
@Controller('chants/community')
export class CommunityChantController {
  constructor(private readonly chants: CommunityChantService) {}

  @Public()
  @Get()
  @ApiOperation({ summary: 'Community jaap totals (Radhe Radhe, Ram) and the shared goal' })
  @ApiOkResponse({ type: [CommunityChantResponse] })
  totals(): Promise<CommunityChantResponse[]> {
    return this.chants.totals();
  }

  /** Signed-in users and guests add their chants in small batches. */
  @Post(':key')
  @HttpCode(200)
  @Throttle({ default: { limit: 30, ttl: 60_000 } })
  @ApiOkResponse({ type: AddChantsResponse })
  async add(
    @Param('key', new ParseEnumPipe(COMMUNITY_CHANTS)) key: CommunityChantKey,
    @Body() dto: AddChantsDto,
  ): Promise<AddChantsResponse> {
    return { total: await this.chants.add(key, dto.count) };
  }
}
