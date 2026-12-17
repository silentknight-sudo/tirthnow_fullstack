import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsDateString,
  IsEnum,
  IsBoolean,
  IsIn,
  IsInt,
  IsLatitude,
  IsLongitude,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { SANKALP_KEYS } from '../../inventory';
import { OrderStatus, OrderType, VehicleClass } from '@prisma/client';
import { CursorQueryDto } from '../../../core/http';

const DATE = /^\d{4}-\d{2}-\d{2}$/;

export class ProductLineInputDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() productId!: string;
  @ApiProperty({ example: 2 }) @IsInt() @Min(1) @Max(50) quantity!: number;
}

export class HotelOrderDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() roomTypeId!: string;
  @ApiProperty({ example: '2026-10-20' }) @Matches(DATE) checkIn!: string;
  @ApiProperty({ example: '2026-10-22' }) @Matches(DATE) checkOut!: string;
  @ApiProperty({ example: 1 }) @IsInt() @Min(1) @Max(10) rooms!: number;
  @ApiProperty({ example: 2 }) @IsInt() @Min(1) @Max(40) guests!: number;
  @ApiPropertyOptional({ example: 'Radha Krishna Das' })
  @IsOptional()
  @IsString()
  @MaxLength(80)
  guestName?: string;
  @ApiPropertyOptional({ example: '+919876543210' })
  @IsOptional()
  @Matches(/^\+[1-9]\d{6,14}$/)
  guestPhone?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(500) specialRequests?: string;
}

export class PlaceDto {
  @ApiProperty() @IsLatitude() lat!: number;
  @ApiProperty() @IsLongitude() lng!: number;
  @ApiPropertyOptional({ example: 'Banke Bihari gate 2' })
  @IsOptional()
  @IsString()
  @MaxLength(200)
  address?: string;
}

export class CabOrderDto {
  @ApiProperty({ format: 'uuid', description: 'Vendor from the chosen estimate' })
  @IsUUID()
  vendorId!: string;
  @ApiProperty({ enum: VehicleClass }) @IsEnum(VehicleClass) vehicleClass!: VehicleClass;
  @ApiProperty({ type: PlaceDto }) @ValidateNested() @Type(() => PlaceDto) pickup!: PlaceDto;
  @ApiProperty({ type: PlaceDto }) @ValidateNested() @Type(() => PlaceDto) drop!: PlaceDto;
  @ApiProperty({ description: 'Pickup time (ISO)' }) @IsDateString() pickupAt!: string;
  @ApiPropertyOptional() @IsOptional() @IsInt() @Min(1) @Max(30) passengers?: number;
}

export class FoodLineDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() menuItemId!: string;
  @ApiProperty({ example: 2 }) @IsInt() @Min(1) @Max(20) quantity!: number;
}

export class FoodOrderDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() restaurantId!: string;
  @ApiProperty({ type: [FoodLineDto] })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(30)
  @ValidateNested({ each: true })
  @Type(() => FoodLineDto)
  items!: FoodLineDto[];
  @ApiPropertyOptional({ enum: ['pickup', 'dine_in'], default: 'pickup' })
  @IsOptional()
  @IsIn(['pickup', 'dine_in'])
  mode?: 'pickup' | 'dine_in';
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(300) notes?: string;
}

export class ExperienceOrderDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() slotId!: string;
  @ApiProperty({ example: 2 }) @IsInt() @Min(1) @Max(500) seats!: number;

  @ApiPropertyOptional({
    enum: ['at_home', 'at_temple', 'online'],
    description: 'Pandit Ji services: where the puja or consultation happens',
  })
  @IsOptional()
  @IsIn(['at_home', 'at_temple', 'online'])
  mode?: 'at_home' | 'at_temple' | 'online';

  @ApiPropertyOptional({ description: 'Address for an at-home puja', maxLength: 200 })
  @IsOptional()
  @IsString()
  @MinLength(5)
  @MaxLength(200)
  address?: string;

  @ApiPropertyOptional({
    description: 'Sankalp names and gotra, or birth date, time and place for jyotish',
    maxLength: 500,
  })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;

  @ApiPropertyOptional({
    enum: SANKALP_KEYS,
    description: 'Sankalp Seva: the category of the wish (required for sankalp services)',
  })
  @IsOptional()
  @IsIn(SANKALP_KEYS)
  sankalpCategory?: string;
}

export class DeliveryAddressDto {
  @ApiProperty({ example: 'Radha Sharma' }) @IsString() @MinLength(2) @MaxLength(60) name!: string;
  @ApiProperty({ example: '+919876543210' }) @Matches(/^\+91[6-9]\d{9}$/) phoneE164!: string;
  @ApiProperty({ example: 'Room 12, Radha Niwas, Raman Reti' })
  @IsString()
  @MinLength(5)
  @MaxLength(200)
  line1!: string;
  @ApiProperty({ example: 'Vrindavan' }) @IsString() @MinLength(2) @MaxLength(60) city!: string;
  @ApiProperty({ example: '281121' }) @Matches(/^\d{6}$/) pincode!: string;
}

export class ProductOrderDto {
  @ApiProperty({ type: [ProductLineInputDto] })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(30)
  @ValidateNested({ each: true })
  @Type(() => ProductLineInputDto)
  items!: ProductLineInputDto[];

  @ApiProperty({ enum: ['delivery', 'pickup'] })
  @IsIn(['delivery', 'pickup'])
  mode!: 'delivery' | 'pickup';

  @ApiPropertyOptional({ type: DeliveryAddressDto })
  @ValidateIf((o: ProductOrderDto) => o.mode === 'delivery')
  @ValidateNested()
  @Type(() => DeliveryAddressDto)
  address?: DeliveryAddressDto;

  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(300) notes?: string;
}

/** One body per booking type; exactly the block matching `type` must be present. */
export class CreateOrderDto {
  @ApiProperty({ enum: ['hotel', 'cab', 'food', 'experience', 'product'] })
  @IsIn(['hotel', 'cab', 'food', 'experience', 'product'])
  type!: Exclude<OrderType, 'transit'>;

  @ApiPropertyOptional({ example: 'RADHE10', description: "The vendor's coupon code" })
  @IsOptional()
  @Matches(/^[A-Z0-9]{4,16}$/)
  couponCode?: string;

  @ApiPropertyOptional({
    description:
      'Pay part of the platform fee with wallet coins (1 coin = REWARD_COIN_VALUE_PAISE)',
  })
  @IsOptional()
  @IsBoolean()
  useCoins?: boolean;

  @ApiPropertyOptional({ type: ProductOrderDto })
  @ValidateIf((o: CreateOrderDto) => o.type === 'product')
  @ValidateNested()
  @Type(() => ProductOrderDto)
  product?: ProductOrderDto;

  @ApiPropertyOptional({ type: HotelOrderDto })
  @ValidateIf((o: CreateOrderDto) => o.type === 'hotel')
  @ValidateNested()
  @Type(() => HotelOrderDto)
  hotel?: HotelOrderDto;

  @ApiPropertyOptional({ type: CabOrderDto })
  @ValidateIf((o: CreateOrderDto) => o.type === 'cab')
  @ValidateNested()
  @Type(() => CabOrderDto)
  cab?: CabOrderDto;

  @ApiPropertyOptional({ type: FoodOrderDto })
  @ValidateIf((o: CreateOrderDto) => o.type === 'food')
  @ValidateNested()
  @Type(() => FoodOrderDto)
  food?: FoodOrderDto;

  @ApiPropertyOptional({ type: ExperienceOrderDto })
  @ValidateIf((o: CreateOrderDto) => o.type === 'experience')
  @ValidateNested()
  @Type(() => ExperienceOrderDto)
  experience?: ExperienceOrderDto;
}

export class VerifyPaymentDto {
  @ApiProperty() @IsString() @MaxLength(100) providerOrderId!: string;
  @ApiProperty() @IsString() @MaxLength(100) providerPaymentId!: string;
  @ApiProperty() @IsString() @MaxLength(256) signature!: string;
}

export class CancelOrderDto {
  @ApiProperty({ example: 'change_of_plans' }) @Matches(/^[a-z_]{3,40}$/) reasonCode!: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(500) reasonText?: string;
}

export class ReasonDto {
  @ApiProperty() @IsString() @MinLength(3) @MaxLength(500) reason!: string;
}

export class StartOrderDto {
  @ApiPropertyOptional({ description: 'Ride OTP the passenger reads out (required for cabs)' })
  @IsOptional()
  @Matches(/^\d{4}$/)
  otp?: string;
}

export class AdminRefundDto {
  @ApiProperty({ example: 50000 }) @IsInt() @Min(1) amountPaise!: number;
  @ApiProperty() @IsString() @MinLength(3) @MaxLength(500) reason!: string;
}

export class OrderQueryDto extends CursorQueryDto {
  @ApiPropertyOptional({ enum: OrderStatus })
  @IsOptional()
  @IsEnum(OrderStatus)
  status?: OrderStatus;
  @ApiPropertyOptional({ enum: OrderType }) @IsOptional() @IsEnum(OrderType) type?: OrderType;
}

export class AdminOrderQueryDto extends OrderQueryDto {
  @ApiPropertyOptional({ format: 'uuid' }) @IsOptional() @IsUUID() vendorId?: string;
  @ApiPropertyOptional({ format: 'uuid' }) @IsOptional() @IsUUID() userId?: string;
  @ApiPropertyOptional({ example: 'TN-2610-AB3K9' })
  @IsOptional()
  @Matches(/^TN-\d{4}-[A-Z0-9]{5}$/)
  code?: string;
}

export class OrderItemResponse {
  @ApiProperty() itemType!: string;
  @ApiProperty({ type: String, nullable: true }) refId!: string | null;
  @ApiProperty({ type: String, nullable: true }) stayDate!: string | null;
  @ApiProperty() quantity!: number;
  @ApiProperty() unitPricePaise!: number;
  @ApiProperty() totalPaise!: number;
  @ApiProperty({ type: Object }) snapshot!: unknown;
}

export class StatusHistoryResponse {
  @ApiProperty({ type: String, nullable: true }) from!: string | null;
  @ApiProperty() to!: string;
  @ApiProperty() actorType!: string;
  @ApiProperty({ type: String, nullable: true }) reason!: string | null;
  @ApiProperty() at!: string;
}

export class PaymentIntentResponse {
  @ApiProperty({ format: 'uuid' }) paymentId!: string;
  @ApiProperty({ example: 'razorpay' }) provider!: string;
  @ApiProperty() providerOrderId!: string;
  @ApiProperty() keyId!: string;
  @ApiProperty() amountPaise!: number;
  @ApiProperty({ enum: ['INR'] }) currency!: 'INR';
}

export class OrderResponse {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty() code!: string;
  @ApiProperty({ enum: OrderType }) type!: OrderType;
  @ApiProperty({ enum: OrderStatus }) status!: OrderStatus;
  @ApiProperty({ type: String, nullable: true }) subStatus!: string | null;
  @ApiProperty({ format: 'uuid' }) userId!: string;
  @ApiProperty({ type: String, nullable: true }) vendorId!: string | null;
  @ApiProperty() subtotalPaise!: number;
  @ApiProperty() taxPaise!: number;
  @ApiProperty() feePaise!: number;
  @ApiProperty() discountPaise!: number;
  @ApiProperty({ description: 'Paid with wallet coins (already taken off feePaise)' })
  coinsDiscountPaise!: number;
  @ApiProperty() totalPaise!: number;
  @ApiProperty({ type: String, nullable: true }) serviceStartsAt!: string | null;
  @ApiProperty({ type: String, nullable: true }) serviceEndsAt!: string | null;
  @ApiProperty({ type: String, nullable: true }) holdExpiresAt!: string | null;
  @ApiProperty({ type: Object }) details!: unknown;
  @ApiProperty({ type: [OrderItemResponse] }) items!: OrderItemResponse[];
  @ApiPropertyOptional({ type: [StatusHistoryResponse] }) history?: StatusHistoryResponse[];
  @ApiPropertyOptional({ description: 'Refunded so far, paise' }) refundedPaise?: number;
  @ApiProperty() createdAt!: string;
}

/** Cursor page of the caller's orders. */
export class OrderPageResponse {
  @ApiProperty({ type: [OrderResponse] }) data!: OrderResponse[];
  @ApiProperty({ nullable: true, type: String }) nextCursor!: string | null;
}

export class CreateOrderResponse {
  @ApiProperty({ type: OrderResponse }) order!: OrderResponse;
  @ApiProperty({
    type: PaymentIntentResponse,
    nullable: true,
    description: 'Null when nothing is payable',
  })
  payment!: PaymentIntentResponse | null;
}

export class CancellationPreviewResponse {
  @ApiProperty() allowed!: boolean;
  @ApiProperty() refundPaise!: number;
  @ApiProperty() penaltyPaise!: number;
  @ApiProperty() reason!: string;
}

export class CabLocationDto {
  @ApiProperty({ example: 27.5806 }) @IsLatitude() lat!: number;
  @ApiProperty({ example: 77.6996 }) @IsLongitude() lng!: number;
  @ApiPropertyOptional({ minimum: 0, maximum: 359 })
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(359)
  headingDeg?: number;
  @ApiPropertyOptional({ minimum: 0, maximum: 200 })
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(200)
  speedKph?: number;
}

export class CabTrackingResponse {
  @ApiProperty() orderId!: string;
  @ApiProperty({ nullable: true, type: Number }) lat!: number | null;
  @ApiProperty({ nullable: true, type: Number }) lng!: number | null;
  @ApiProperty({ nullable: true, type: Number }) headingDeg!: number | null;
  @ApiProperty({ nullable: true, type: Number }) speedKph!: number | null;
  @ApiProperty({ nullable: true, type: String }) at!: string | null;
  @ApiProperty({ description: 'Socket.IO room for live updates (event cab.location)' })
  room!: string;
}
