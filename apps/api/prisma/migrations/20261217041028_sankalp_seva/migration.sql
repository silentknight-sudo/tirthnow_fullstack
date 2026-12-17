-- AlterEnum
ALTER TYPE "experience_kind" ADD VALUE 'sankalp';

-- CreateTable
CREATE TABLE "sankalp_mantras" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vendor_id" UUID NOT NULL,
    "category" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "mantra_text" TEXT NOT NULL,
    "meaning" TEXT,
    "jap_count" INTEGER NOT NULL,
    "pandit_name" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "sankalp_mantras_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "sankalp_mantras_vendor_id_category_idx" ON "sankalp_mantras"("vendor_id", "category");

-- AddForeignKey
ALTER TABLE "sankalp_mantras" ADD CONSTRAINT "sankalp_mantras_vendor_id_fkey" FOREIGN KEY ("vendor_id") REFERENCES "vendors"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
