import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import {
  ArrayMaxSize,
  IsArray,
  IsEmail,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  IsUrl,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { Type } from 'class-transformer';

export const CMS_STATUSES = ['draft', 'published', 'archived'] as const;
export const EMPLOYMENT_TYPES = [
  'full_time',
  'part_time',
  'contract',
  'internship',
  'freelance',
] as const;
const SLUG = /^[a-z0-9\p{L}]+(?:-[a-z0-9\p{L}]+)*$/u;

export class CmsListQuery {
  @ApiPropertyOptional({ enum: CMS_STATUSES })
  @IsOptional()
  @IsIn(CMS_STATUSES)
  status?: (typeof CMS_STATUSES)[number];
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(80) q?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(40) tag?: string;
  @ApiPropertyOptional({ maximum: 50 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(50)
  limit?: number;
  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() @Min(0) offset?: number;
}

export class JobDto {
  @ApiProperty() @IsString() @MinLength(3) @MaxLength(120) title!: string;
  @ApiPropertyOptional() @IsOptional() @Matches(SLUG) @MaxLength(80) slug?: string;
  @ApiProperty() @IsString() @MinLength(2) @MaxLength(60) department!: string;
  @ApiProperty() @IsString() @MinLength(2) @MaxLength(80) location!: string;
  @ApiProperty({ enum: EMPLOYMENT_TYPES }) @IsIn(EMPLOYMENT_TYPES) employmentType!: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(60) experience?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(60) salaryRange?: string;
  @ApiProperty() @IsString() @MinLength(10) @MaxLength(300) summary!: string;
  @ApiProperty() @IsString() @MaxLength(50_000) descriptionHtml!: string;
  @ApiPropertyOptional() @IsOptional() @IsEmail() applyEmail?: string;
  @ApiPropertyOptional()
  @IsOptional()
  @IsUrl({ protocols: ['https'], require_protocol: true })
  applyUrl?: string;
  @ApiPropertyOptional({ enum: CMS_STATUSES })
  @IsOptional()
  @IsIn(CMS_STATUSES)
  status?: (typeof CMS_STATUSES)[number];
}
export class JobPatchDto extends PartialType(JobDto) {}

export class PostDto {
  @ApiProperty() @IsString() @MinLength(3) @MaxLength(160) title!: string;
  @ApiPropertyOptional() @IsOptional() @Matches(SLUG) @MaxLength(80) slug?: string;
  @ApiProperty() @IsString() @MinLength(10) @MaxLength(400) excerpt!: string;
  @ApiProperty() @IsString() @MaxLength(200_000) contentHtml!: string;
  @ApiPropertyOptional()
  @IsOptional()
  @IsUrl({ protocols: ['https'], require_protocol: true })
  coverImageUrl?: string;
  @ApiProperty() @IsString() @MinLength(2) @MaxLength(80) authorName!: string;
  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  @MaxLength(40, { each: true })
  tags?: string[];
  @ApiPropertyOptional({ enum: ['en', 'hi'] }) @IsOptional() @IsIn(['en', 'hi']) language?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(70) seoTitle?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(170) seoDescription?: string;
  @ApiPropertyOptional({ enum: CMS_STATUSES })
  @IsOptional()
  @IsIn(CMS_STATUSES)
  status?: (typeof CMS_STATUSES)[number];
}
export class PostPatchDto extends PartialType(PostDto) {}

export class JobResponse {
  @ApiProperty() id!: string;
  @ApiProperty() slug!: string;
  @ApiProperty() title!: string;
  @ApiProperty() department!: string;
  @ApiProperty() location!: string;
  @ApiProperty() employmentType!: string;
  @ApiProperty({ nullable: true, type: String }) experience!: string | null;
  @ApiProperty({ nullable: true, type: String }) salaryRange!: string | null;
  @ApiProperty() summary!: string;
  @ApiProperty() descriptionHtml!: string;
  @ApiProperty({ nullable: true, type: String }) applyEmail!: string | null;
  @ApiProperty({ nullable: true, type: String }) applyUrl!: string | null;
  @ApiProperty({ enum: CMS_STATUSES }) status!: string;
  @ApiProperty({ nullable: true, type: String }) publishedAt!: Date | null;
  @ApiProperty() createdAt!: Date;
  @ApiProperty() updatedAt!: Date;
}

export class PostResponse {
  @ApiProperty() id!: string;
  @ApiProperty() slug!: string;
  @ApiProperty() title!: string;
  @ApiProperty() excerpt!: string;
  @ApiProperty() contentHtml!: string;
  @ApiProperty({ nullable: true, type: String }) coverImageUrl!: string | null;
  @ApiProperty() authorName!: string;
  @ApiProperty({ type: [String] }) tags!: string[];
  @ApiProperty() language!: string;
  @ApiProperty() readMinutes!: number;
  @ApiProperty({ nullable: true, type: String }) seoTitle!: string | null;
  @ApiProperty({ nullable: true, type: String }) seoDescription!: string | null;
  @ApiProperty({ enum: CMS_STATUSES }) status!: string;
  @ApiProperty({ nullable: true, type: String }) publishedAt!: Date | null;
  @ApiProperty() createdAt!: Date;
  @ApiProperty() updatedAt!: Date;
}

export class JobListResponse {
  @ApiProperty({ type: [JobResponse] }) data!: JobResponse[];
  @ApiProperty() total!: number;
}
export class PostListResponse {
  @ApiProperty({ type: [PostResponse] }) data!: PostResponse[];
  @ApiProperty() total!: number;
}
