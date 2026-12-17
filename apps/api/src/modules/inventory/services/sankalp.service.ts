import { HttpStatus, Injectable } from '@nestjs/common';
import { type SankalpMantra } from '@prisma/client';
import { ERROR_CODES } from '@tirth-now/shared-types';
import { AuditService } from '../../../core/audit';
import { type AuthPrincipal } from '../../../core/auth';
import { AppException } from '../../../core/http';
import { PrismaService } from '../../../core/prisma';
import {
  type CreateSankalpMantraDto,
  type SankalpCategoryResponse,
  type SankalpMantraQueryDto,
  type SankalpMantraResponse,
  type UpdateSankalpMantraDto,
} from '../dto/sankalp.dto';
import { SANKALP_CATEGORIES } from '../sankalp-catalogue';

/** Vendor types that can offer Sankalp Seva. */
const SANKALP_VENDOR_TYPES = new Set(['pandit', 'experience', 'multi']);

/** Sankalp Seva: categories and the mantras pandits chant for each (ADR-0022). */
@Injectable()
export class SankalpService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  async categories(): Promise<SankalpCategoryResponse[]> {
    const counts = await this.prisma.sankalpMantra.groupBy({
      by: ['category'],
      where: { isActive: true, vendor: { status: 'active', deletedAt: null } },
      _count: { _all: true },
    });
    const byKey = new Map(counts.map((c) => [c.category, c._count._all]));
    return SANKALP_CATEGORIES.map((c) => ({ ...c, mantraCount: byKey.get(c.key) ?? 0 }));
  }

  /** Active mantras of listed vendors (what a pilgrim may see). */
  async publicMantras(q: SankalpMantraQueryDto): Promise<SankalpMantraResponse[]> {
    const rows = await this.prisma.sankalpMantra.findMany({
      where: {
        isActive: true,
        vendor: { status: 'active', deletedAt: null },
        ...(q.vendorId ? { vendorId: q.vendorId } : {}),
        ...(q.category ? { category: q.category } : {}),
      },
      orderBy: { updatedAt: 'desc' },
      take: q.limit ?? 50,
    });
    return rows.map(toResponse);
  }

  /** The vendor's active mantra for a category, snapshotted onto sankalp orders. */
  async activeFor(vendorId: string, category: string): Promise<SankalpMantra | null> {
    return this.prisma.sankalpMantra.findFirst({
      where: { vendorId, category, isActive: true },
      orderBy: { updatedAt: 'desc' },
    });
  }

  async listForVendor(vendorId: string): Promise<SankalpMantraResponse[]> {
    const rows = await this.prisma.sankalpMantra.findMany({
      where: { vendorId },
      orderBy: [{ isActive: 'desc' }, { updatedAt: 'desc' }],
    });
    return rows.map(toResponse);
  }

  async create(
    actor: AuthPrincipal,
    vendorId: string,
    dto: CreateSankalpMantraDto,
  ): Promise<SankalpMantraResponse> {
    await this.assertSankalpVendor(vendorId);
    const m = await this.prisma.sankalpMantra.create({
      data: {
        vendorId,
        category: dto.category,
        name: dto.name.trim(),
        mantraText: dto.mantraText.trim(),
        meaning: dto.meaning?.trim() || null,
        japCount: dto.japCount,
        panditName: dto.panditName?.trim() || null,
        isActive: dto.isActive ?? true,
      },
    });
    await this.audit.record({
      actor,
      action: 'sankalp_mantra.create',
      entityType: 'sankalp_mantra',
      entityId: m.id,
    });
    return toResponse(m);
  }

  async update(
    actor: AuthPrincipal,
    vendorId: string,
    id: string,
    dto: UpdateSankalpMantraDto,
  ): Promise<SankalpMantraResponse> {
    await this.owned(vendorId, id);
    const m = await this.prisma.sankalpMantra.update({
      where: { id },
      data: {
        category: dto.category,
        name: dto.name?.trim(),
        mantraText: dto.mantraText?.trim(),
        meaning: dto.meaning === undefined ? undefined : dto.meaning.trim() || null,
        japCount: dto.japCount,
        panditName: dto.panditName === undefined ? undefined : dto.panditName.trim() || null,
        isActive: dto.isActive,
      },
    });
    await this.audit.record({
      actor,
      action: 'sankalp_mantra.update',
      entityType: 'sankalp_mantra',
      entityId: id,
    });
    return toResponse(m);
  }

  async remove(actor: AuthPrincipal, vendorId: string, id: string): Promise<void> {
    await this.owned(vendorId, id);
    await this.prisma.sankalpMantra.delete({ where: { id } });
    await this.audit.record({
      actor,
      action: 'sankalp_mantra.delete',
      entityType: 'sankalp_mantra',
      entityId: id,
    });
  }

  private async owned(vendorId: string, id: string): Promise<SankalpMantra> {
    const m = await this.prisma.sankalpMantra.findUnique({ where: { id } });
    if (!m || m.vendorId !== vendorId) throw AppException.notFound('Mantra not found');
    return m;
  }

  private async assertSankalpVendor(vendorId: string): Promise<void> {
    const v = await this.prisma.vendor.findUnique({
      where: { id: vendorId },
      select: { type: true },
    });
    if (!v || !SANKALP_VENDOR_TYPES.has(v.type))
      throw new AppException(
        ERROR_CODES.AUTH_FORBIDDEN,
        HttpStatus.FORBIDDEN,
        'Only Pandit Ji and experience partners can add sankalp mantras',
      );
  }
}

function toResponse(m: SankalpMantra): SankalpMantraResponse {
  return {
    id: m.id,
    vendorId: m.vendorId,
    category: m.category,
    name: m.name,
    mantraText: m.mantraText,
    meaning: m.meaning,
    japCount: m.japCount,
    panditName: m.panditName,
    isActive: m.isActive,
    updatedAt: m.updatedAt.toISOString(),
  };
}
