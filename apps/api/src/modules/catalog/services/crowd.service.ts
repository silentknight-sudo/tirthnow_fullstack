import { Inject, Injectable, Logger } from '@nestjs/common';
import { type Lang } from '@tirth-now/shared-types';
import { CacheService } from '../../../core/cache';
import { APP_CONFIG, type AppConfig } from '../../../core/config';
import { t } from '../../../core/i18n';
import { PrismaService } from '../../../core/prisma';
import { CROWD_PROVIDER, type CrowdProvider, type CrowdReading } from '../../../core/providers';
import { FilesFacade } from '../../files';
import { type CrowdOverviewResponse, type TempleCrowdResponse } from '../dto/catalog-responses.dto';

/** Busy % bands: low < 35 ≤ moderate < 70 ≤ high. */
export const CROWD_BANDS = [
  { level: 'low', minPercent: 0, maxPercent: 34 },
  { level: 'moderate', minPercent: 35, maxPercent: 69 },
  { level: 'high', minPercent: 70, maxPercent: 100 },
] as const;

export const crowdBand = (pct: number): 'low' | 'moderate' | 'high' =>
  pct >= 70 ? 'high' : pct >= 35 ? 'moderate' : 'low';

/** Rough people at the busiest hour, from the temple's usual crowd level (0–4). */
export const peakCapacity = (crowdLevel: number): number =>
  600 + Math.min(4, Math.max(0, crowdLevel)) * 1100;

const roundTo = (n: number, step: number) => Math.round(n / step) * step;

@Injectable()
export class CrowdService {
  private readonly log = new Logger(CrowdService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly files: FilesFacade,
    private readonly cache: CacheService,
    @Inject(CROWD_PROVIDER) private readonly provider: CrowdProvider,
    @Inject(APP_CONFIG) private readonly config: AppConfig,
  ) {}

  async overview(lang: Lang): Promise<CrowdOverviewResponse> {
    const temples = await this.prisma.temple.findMany({
      where: { deletedAt: null, isPublished: true },
      include: { cover: true, city: true },
      orderBy: { slug: 'asc' },
      take: 200,
    });
    const ttl = this.config.crowd.cacheSeconds;
    const rows: TempleCrowdResponse[] = await Promise.all(
      temples.map(async (tp) => {
        const name = t(tp.nameI18n, lang);
        const reading = await this.cache
          .getOrSet<CrowdReading | null>(`crowd:${this.provider.name}:${tp.id}`, ttl, () =>
            this.provider.reading({
              id: tp.id,
              name: t(tp.nameI18n, 'en'),
              address: tp.address,
              lat: tp.lat,
              lng: tp.lng,
              baseline: tp.crowdLevel,
            }),
          )
          .catch((err: unknown) => {
            this.log.warn(`crowd reading failed for ${tp.slug}: ${String(err)}`);
            return null;
          });
        const busyPercent = reading?.busyPercent ?? Math.min(100, tp.crowdLevel * 22);
        const peak = peakCapacity(tp.crowdLevel);
        return {
          templeId: tp.id,
          slug: tp.slug,
          name,
          city: t(tp.city.nameI18n, lang),
          coverUrl:
            tp.cover && tp.cover.status === 'ready'
              ? await this.files.url(tp.cover, 'medium')
              : null,
          level: crowdBand(busyPercent),
          busyPercent,
          approxPeople: roundTo((busyPercent / 100) * peak, 10),
          peakCapacity: peak,
          live: reading?.live ?? false,
        };
      }),
    );
    rows.sort((a, b) => b.busyPercent - a.busyPercent || a.name.localeCompare(b.name));
    return {
      updatedAt: new Date().toISOString(),
      source: this.provider.name,
      bands: CROWD_BANDS.map((b) => ({
        ...b,
        temples: rows.filter((r) => r.level === b.level).length,
      })),
      temples: rows,
    };
  }
}
