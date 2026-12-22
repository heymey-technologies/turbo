import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Known distracting Android apps for Focus blocking (CLAUDE.md section 10a, item 10). The app sorts the learner's
 * installed apps into these categories and preselects the ones marked `defaultBlocked`. Staff keep the list in Desk.
 * The learner's own choices never leave the phone.
 */
export const DistractingCategory = z.enum(["social", "games", "video", "shopping", "chat"]).openapi("DistractingCategory");

/** Android package name: dot-separated segments of letters, digits and underscores. */
export const AndroidPackage = z
  .string()
  .min(3)
  .max(150)
  .regex(/^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/)
  .openapi("AndroidPackage");

export const DistractingApp = z
  .object({
    packageName: AndroidPackage,
    name: z.string(),
    category: DistractingCategory,
    defaultBlocked: z.boolean(),
  })
  .openapi("DistractingApp");

export const DistractingAppList = z
  .object({ items: z.array(DistractingApp), updatedAt: z.iso.datetime().nullable() })
  .openapi("DistractingAppList");

export const DeskDistractingApp = DistractingApp.extend({
  active: z.boolean(),
  updatedBy: z.string().nullable(),
  updatedAt: z.iso.datetime(),
}).openapi("DeskDistractingApp");

export const DeskDistractingAppList = z.object({ items: z.array(DeskDistractingApp) }).openapi("DeskDistractingAppList");

export const SaveDistractingAppBody = z
  .object({
    packageName: AndroidPackage,
    name: z.string().trim().min(1).max(80),
    category: DistractingCategory,
    defaultBlocked: z.boolean(),
    active: z.boolean().optional(),
  })
  .openapi("SaveDistractingAppBody");

export const RemoveDistractingAppBody = z.object({ packageName: AndroidPackage }).openapi("RemoveDistractingAppBody");

export const DistractingAppRemoved = z.object({ removed: z.boolean() }).openapi("DistractingAppRemoved");
