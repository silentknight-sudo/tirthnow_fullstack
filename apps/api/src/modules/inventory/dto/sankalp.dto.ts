import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { SANKALP_KEYS } from '../sankalp-catalogue';

export class SankalpCategoryResponse {
  @ApiProperty({ example: 'health' }) key!: string;
  @ApiProperty() en!: string;
  @ApiProperty() hi!: string;
  @ApiProperty({ description: 'Active mantras across listed vendors' }) mantraCount!: number;
}

export class CreateSankalpMantraDto {
  @ApiProperty({ enum: SANKALP_KEYS }) @IsIn(SANKALP_KEYS) category!: string;
  @ApiProperty({ example: 'महामृत्युंजय मंत्र' })
  @IsString()
  @MinLength(2)
  @MaxLength(80)
  name!: string;
  @ApiProperty({ example: 'ॐ त्र्यम्बकं यजामहे…' })
  @IsString()
  @MinLength(2)
  @MaxLength(1000)
  mantraText!: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(500) meaning?: string;
  @ApiProperty({ example: 108 }) @IsInt() @Min(1) @Max(1_250_000) japCount!: number;
  @ApiPropertyOptional({ example: 'पं. रमेश शास्त्री' })
  @IsOptional()
  @IsString()
  @MaxLength(60)
  panditName?: string;
  @ApiPropertyOptional({ default: true }) @IsOptional() @IsBoolean() isActive?: boolean;
}
export class UpdateSankalpMantraDto extends PartialType(CreateSankalpMantraDto) {}

export class SankalpMantraResponse {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ format: 'uuid' }) vendorId!: string;
  @ApiProperty() category!: string;
  @ApiProperty() name!: string;
  @ApiProperty() mantraText!: string;
  @ApiProperty({ type: String, nullable: true }) meaning!: string | null;
  @ApiProperty() japCount!: number;
  @ApiProperty({ type: String, nullable: true }) panditName!: string | null;
  @ApiProperty() isActive!: boolean;
  @ApiProperty({ format: 'date-time' }) updatedAt!: string;
}

export class SankalpMantraQueryDto {
  @ApiPropertyOptional({ format: 'uuid' }) @IsOptional() @IsUUID() vendorId?: string;
  @ApiPropertyOptional({ enum: SANKALP_KEYS }) @IsOptional() @IsIn(SANKALP_KEYS) category?: string;
  @ApiPropertyOptional({ default: 50 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number;
}
