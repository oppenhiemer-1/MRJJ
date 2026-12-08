import { createHash, randomBytes } from 'node:crypto';
import { SignJWT, jwtVerify } from 'jose';
import type { Role } from './actor.js';

export const ACCESS_TTL_SECONDS = 15 * 60;
export const REFRESH_TTL_DAYS = 30;

export interface AccessClaims {
  sub: string;
  role: Role;
  dev: string;
}

export async function signAccess(secret: string, claims: AccessClaims): Promise<string> {
  return new SignJWT({ role: claims.role, dev: claims.dev })
    .setProtectedHeader({ alg: 'HS256' })
    .setSubject(claims.sub)
    .setIssuedAt()
    .setExpirationTime(`${ACCESS_TTL_SECONDS}s`)
    .sign(new TextEncoder().encode(secret));
}

export async function verifyAccess(secret: string, token: string): Promise<AccessClaims> {
  const { payload } = await jwtVerify(token, new TextEncoder().encode(secret), { algorithms: ['HS256'] });
  const role = payload['role'];
  const dev = payload['dev'];
  if (typeof payload.sub !== 'string' || typeof dev !== 'string') throw new Error('bad claims');
  if (role !== 'rep' && role !== 'supervisor' && role !== 'admin') throw new Error('bad role');
  return { sub: payload.sub, role, dev };
}

export const newRefreshToken = (): string => randomBytes(48).toString('base64url');

export const hashToken = (token: string): string => createHash('sha256').update(token).digest('hex');
