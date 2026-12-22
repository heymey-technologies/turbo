import { createHash } from "node:crypto";

/** What a signed upload does to the picture before it is stored: longest side 1280, WebP, automatic quality. */
export const MEDIA_TRANSFORMATION = "c_limit,h_1280,w_1280/q_auto:good";
export const MEDIA_FORMAT = "webp";
export const MEDIA_ALLOWED_FORMATS = "jpg,jpeg,png,webp";
export const MEDIA_MAX_BYTES = 5 * 1024 * 1024;

export interface CloudinaryAccount {
  cloudName: string;
  apiKey: string;
  apiSecret: string;
}

/** Reads `cloudinary://KEY:SECRET@CLOUD`. Returns null for anything else, so a bad value turns uploads off. */
export function parseCloudinaryUrl(url: string | undefined): CloudinaryAccount | null {
  const m = /^cloudinary:\/\/([0-9]+):([^@:\s]+)@([a-z0-9_-]+)$/i.exec(url ?? "");
  return m ? { apiKey: m[1] as string, apiSecret: m[2] as string, cloudName: m[3] as string } : null;
}

export interface SignedMediaUpload {
  uploadUrl: string;
  cloudName: string;
  apiKey: string;
  timestamp: number;
  signature: string;
  folder: string;
  transformation: string;
  format: string;
  allowedFormats: string;
  maxBytes: number;
}

/**
 * Cloudinary signed upload: SHA-1 of the sorted `key=value` pairs joined with `&`, with the API secret appended. Only the
 * signature leaves the server; the secret never does. The signature covers the folder, format, allowed formats,
 * transformation and timestamp, so the browser cannot change them.
 */
export function signMediaUpload(account: CloudinaryAccount, purpose: "question" | "option", now: Date): SignedMediaUpload {
  const timestamp = Math.floor(now.getTime() / 1000);
  const folder = `heymey/${purpose === "question" ? "questions" : "options"}`;
  const params: Record<string, string | number> = {
    allowed_formats: MEDIA_ALLOWED_FORMATS,
    folder,
    format: MEDIA_FORMAT,
    timestamp,
    transformation: MEDIA_TRANSFORMATION,
  };
  const toSign = Object.keys(params)
    .sort()
    .map((k) => `${k}=${params[k]}`)
    .join("&");
  const signature = createHash("sha1").update(toSign + account.apiSecret, "utf8").digest("hex");
  return {
    uploadUrl: `https://api.cloudinary.com/v1_1/${account.cloudName}/image/upload`,
    cloudName: account.cloudName,
    apiKey: account.apiKey,
    timestamp,
    signature,
    folder,
    transformation: MEDIA_TRANSFORMATION,
    format: MEDIA_FORMAT,
    allowedFormats: MEDIA_ALLOWED_FORMATS,
    maxBytes: MEDIA_MAX_BYTES,
  };
}

/** Parses cloudinary://KEY:SECRET@CLOUD. Returns null when it is missing or malformed. */
export function cloudinaryFrom(env: { CLOUDINARY_URL?: string | undefined }): CloudinaryAccount | null {
  const m = /^cloudinary:\/\/([0-9]+):([^@\s]+)@([A-Za-z0-9_-]+)$/.exec(env.CLOUDINARY_URL ?? "");
  return m ? { apiKey: m[1] as string, apiSecret: m[2] as string, cloudName: m[3] as string } : null;
}

export const ARTWORK_MAX_BYTES = 1_500_000;

/** One signed upload: image only, JPEG, PNG or WebP, saved as heymey/cosmetics/<key>. */
export function artworkTicket(account: CloudinaryAccount, key: string, nowSeconds: number) {
  const params: Record<string, string> = {
    allowed_formats: "jpg,png,webp",
    folder: "heymey/cosmetics",
    overwrite: "true",
    public_id: key,
    timestamp: String(nowSeconds),
  };
  const toSign = Object.keys(params)
    .sort()
    .map((k) => `${k}=${params[k]}`)
    .join("&");
  const signature = createHash("sha1").update(toSign + account.apiSecret).digest("hex");
  return {
    uploadUrl: `https://api.cloudinary.com/v1_1/${account.cloudName}/image/upload`,
    fields: { ...params, api_key: account.apiKey, signature },
    maxBytes: ARTWORK_MAX_BYTES,
  };
}
