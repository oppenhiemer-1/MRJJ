import 'dotenv/config';
import { z } from 'zod';

const Env = z.object({
  PORT: z.coerce.number().int().default(8080),
  DATABASE_URL: z.string().min(1),
  JWT_SECRET: z.string().min(32),
  ADMIN_USERNAME: z.string().min(1).default('admin'),
  ADMIN_PASSWORD: z.string().min(8),
  ADMIN_FULL_NAME: z.string().default('System Admin'),
  STORAGE_DRIVER: z.enum(['s3', 'local']).default('local'),
  STORAGE_LOCAL_DIR: z.string().default('./storage'),
  S3_ENDPOINT: z.string().optional(),
  S3_REGION: z.string().default('us-east-1'),
  S3_BUCKET: z.string().default('mrj'),
  S3_ACCESS_KEY: z.string().optional(),
  S3_SECRET_KEY: z.string().optional(),
  CORS_ORIGIN: z.string().default('*'),
  /** Login attempts allowed per client IP per minute (refresh gets three times this). */
  LOGIN_RATE_LIMIT: z.coerce.number().int().min(1).default(10),
});

export type Config = z.infer<typeof Env>;

export const config: Config = Env.parse(process.env);
