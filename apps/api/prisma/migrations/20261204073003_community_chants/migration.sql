-- CreateTable
CREATE TABLE "community_chants" (
    "key" TEXT NOT NULL,
    "total" BIGINT NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "community_chants_pkey" PRIMARY KEY ("key")
);
