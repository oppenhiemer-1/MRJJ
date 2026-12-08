import { mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { GetObjectCommand, PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import type { Config } from '../config.js';

export interface Storage {
  put(key: string, body: Buffer, contentType: string): Promise<void>;
  /** A URL the client can GET (signed for S3), or null when served by the API itself. */
  signedUrl(key: string): Promise<string | null>;
  read(key: string): Promise<Buffer>;
}

export function createStorage(cfg: Config): Storage {
  if (cfg.STORAGE_DRIVER === 's3') {
    const s3 = new S3Client({
      region: cfg.S3_REGION,
      endpoint: cfg.S3_ENDPOINT,
      forcePathStyle: true,
      credentials: { accessKeyId: cfg.S3_ACCESS_KEY ?? '', secretAccessKey: cfg.S3_SECRET_KEY ?? '' },
    });
    return {
      put: async (key, body, contentType) => {
        await s3.send(new PutObjectCommand({ Bucket: cfg.S3_BUCKET, Key: key, Body: body, ContentType: contentType }));
      },
      signedUrl: (key) => getSignedUrl(s3, new GetObjectCommand({ Bucket: cfg.S3_BUCKET, Key: key }), { expiresIn: 600 }),
      read: async (key) => {
        const out = await s3.send(new GetObjectCommand({ Bucket: cfg.S3_BUCKET, Key: key }));
        return Buffer.from(await out.Body!.transformToByteArray());
      },
    };
  }
  const root = path.resolve(cfg.STORAGE_LOCAL_DIR);
  const safe = (key: string) => {
    const p = path.resolve(root, key);
    if (!p.startsWith(root)) throw new Error('bad key');
    return p;
  };
  return {
    put: async (key, body) => {
      const p = safe(key);
      await mkdir(path.dirname(p), { recursive: true });
      await writeFile(p, body);
    },
    signedUrl: async () => null,
    read: (key) => readFile(safe(key)),
  };
}
