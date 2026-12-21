import {
  Inject,
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  StreamableFile,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ERROR_CODES, type Lang } from '@tirth-now/shared-types';
import { type AuthPrincipal, CurrentUser, NoGuests, Public } from '../../../core/auth';
import { AppException, CursorQueryDto } from '../../../core/http';
import { APP_CONFIG, type AppConfig } from '../../../core/config';
import { ReqLang } from '../../../core/i18n';
import { VOICE_AGENT_PROVIDER, type VoiceAgentProvider } from '../../../core/providers';
import {
  CreateItineraryDto,
  GuidePlaceQueryDto,
  GuidePlaceResponse,
  LandmarkDto,
  SpeakDto,
  TranscribeDto,
  TranslateDto,
  TranslateResponse,
  VoiceAgentSessionDto,
  VoiceAgentSessionResponse,
  VoiceConfigResponse,
  UpdateItineraryDto,
} from '../dto/ai.dto';
import { TEMPLE_WIKI } from '../data/temple-wiki';
import { findLocalTemples } from '../services/local-guide';
import { ItinerariesService } from '../services/itineraries.service';
import { MediaAiService } from '../services/media-ai.service';
import { PlannerService } from '../services/planner.service';
import { QuotaService } from '../services/quota.service';

const UUID = new ParseUUIDPipe();

@ApiTags('ai')
@ApiBearerAuth()
@Controller('ai')
export class AiController {
  constructor(
    private readonly planner: PlannerService,
    private readonly itineraries: ItinerariesService,
    private readonly media: MediaAiService,
    private readonly quota: QuotaService,
    @Inject(APP_CONFIG) private readonly config: AppConfig,
    @Inject(VOICE_AGENT_PROVIDER) private readonly voiceAgent: VoiceAgentProvider,
  ) {}

  @Get('quota')
  quotaStatus(@CurrentUser() u: AuthPrincipal) {
    return this.quota.status(u);
  }

  @Post('itineraries')
  @NoGuests()
  @ApiOperation({ summary: 'Generate a day-by-day plan (aarti times from temple schedules)' })
  generate(
    @CurrentUser() u: AuthPrincipal,
    @Body() dto: CreateItineraryDto,
    @ReqLang() lang: Lang,
  ) {
    return this.planner.generate(u, dto, lang);
  }

  @Get('itineraries')
  list(@CurrentUser() u: AuthPrincipal, @Query() q: CursorQueryDto) {
    return this.itineraries.list(u, q);
  }

  @Get('itineraries/shared/:token')
  @Public()
  shared(@Param('token') token: string, @ReqLang() lang: Lang) {
    return this.itineraries.shared(token, lang);
  }

  @Get('itineraries/:id')
  get(@CurrentUser() u: AuthPrincipal, @Param('id', UUID) id: string, @ReqLang() lang: Lang) {
    return this.itineraries.get(u, id, lang);
  }

  @Patch('itineraries/:id')
  update(
    @CurrentUser() u: AuthPrincipal,
    @Param('id', UUID) id: string,
    @Body() dto: UpdateItineraryDto,
    @ReqLang() lang: Lang,
  ) {
    return this.itineraries.update(u, id, dto, lang);
  }

  @Delete('itineraries/:id')
  @HttpCode(204)
  async remove(@CurrentUser() u: AuthPrincipal, @Param('id', UUID) id: string): Promise<void> {
    await this.itineraries.remove(u, id);
  }

  @Post('itineraries/:id/share')
  @HttpCode(200)
  share(@CurrentUser() u: AuthPrincipal, @Param('id', UUID) id: string) {
    return this.itineraries.share(u, id);
  }

  @Get('itineraries/:id/pdf')
  @Header('content-type', 'application/pdf')
  async pdf(
    @CurrentUser() u: AuthPrincipal,
    @Param('id', UUID) id: string,
    @ReqLang() lang: Lang,
  ): Promise<StreamableFile> {
    return new StreamableFile(await this.itineraries.pdf(u, id, lang), {
      disposition: `attachment; filename="itinerary-${id}.pdf"`,
    });
  }

  @Post('voice/transcribe')
  @HttpCode(200)
  transcribe(@CurrentUser() u: AuthPrincipal, @Body() dto: TranscribeDto) {
    return this.media.transcribe(u, dto);
  }

  @Public()
  @Get('guide/places')
  @ApiOperation({
    summary: 'Temples from the all-India offline guide that a question names (for answer cards)',
  })
  @ApiOkResponse({ type: [GuidePlaceResponse] })
  guidePlaces(@Query() dto: GuidePlaceQueryDto): GuidePlaceResponse[] {
    return findLocalTemples(dto.q, 1).map((t) => ({
      name: t.name,
      place: t.place,
      state: t.state,
      deity: t.deity,
      bestTime: t.bestTime,
      reach: t.reach,
      tags: t.tags,
      ...(TEMPLE_WIKI[t.name] ? { wikiTitle: TEMPLE_WIKI[t.name] } : {}),
    }));
  }

  @Public()
  @Get('voice/config')
  @ApiOperation({
    summary: 'Whether the app should play server voice (human) instead of device TTS',
  })
  @ApiOkResponse({ type: VoiceConfigResponse })
  voiceConfig(): VoiceConfigResponse {
    const e = this.config.ai.elevenlabs;
    return {
      humanVoice: this.config.ai.ttsProvider === 'elevenlabs',
      liveAgent: Boolean(e.apiKey && e.agentId),
      panditAgent: Boolean(e.apiKey && e.panditAgentId),
    };
  }

  @Post('voice/agent-session')
  @HttpCode(200)
  @NoGuests()
  @ApiOperation({
    summary: 'Start a live voice call with the guide or AI Pandit Ji (counts against AI quota)',
  })
  @ApiOkResponse({ type: VoiceAgentSessionResponse })
  async agentSession(
    @CurrentUser() u: AuthPrincipal,
    @Body() dto: VoiceAgentSessionDto,
  ): Promise<VoiceAgentSessionResponse> {
    const session = await this.voiceAgent.conversationToken(dto.agent ?? 'guide');
    if (!session)
      throw new AppException(
        ERROR_CODES.SERVICE_UNAVAILABLE,
        HttpStatus.SERVICE_UNAVAILABLE,
        'Live voice guide is not configured',
      );
    await this.quota.consume(u);
    return session;
  }

  @Post('voice/speak')
  @HttpCode(200)
  speak(@CurrentUser() u: AuthPrincipal, @Body() dto: SpeakDto, @ReqLang() lang: Lang) {
    return this.media.speak(u, dto, lang);
  }

  @Post('voice/translate')
  @HttpCode(200)
  @ApiOperation({ summary: 'Translate an answer into the listening language before speaking it' })
  @ApiOkResponse({ type: TranslateResponse })
  translate(
    @CurrentUser() u: AuthPrincipal,
    @Body() dto: TranslateDto,
  ): Promise<TranslateResponse> {
    return this.media.translate(u, dto);
  }

  @Post('landmark')
  @HttpCode(200)
  @ApiOperation({ summary: 'Which temple is in this photo?' })
  landmark(@CurrentUser() u: AuthPrincipal, @Body() dto: LandmarkDto, @ReqLang() lang: Lang) {
    return this.media.landmark(u, dto, lang);
  }
}
