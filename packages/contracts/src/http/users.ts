import { z } from "../zod.js";
import { CalendarDate } from "./common.js";
import { Community, District, Qualification, Role, SpecialCategory } from "./reference.js";

/** Eligibility profile answers from onboarding (§17.1 step 2). Stored only after sign-in, with consent. */
export const ProfileAnswers = z
  .object({
    dateOfBirth: CalendarDate,
    qualification: Qualification,
    degreeSubject: z.string().max(80).optional(),
    /** Tamil Nadu community. Asked only for Tamil Nadu state exams (plan v2: all exams); null otherwise. */
    community: Community.nullable().default(null),
    pstm: z.boolean().nullable().default(null).openapi({ description: "Studied in Tamil medium (PSTM). TN exams only; null otherwise." }),
    specialCategories: z.array(SpecialCategory).max(3).default([]),
  })
  .openapi("ProfileAnswers");

export const Me = z
  .object({
    id: z.uuid(),
    email: z.email().nullable().openapi({ description: "null for a guest (no email yet)" }),
    isGuest: z.boolean(),
    nickname: z.string().nullable(),
    avatarId: z.number().int().min(1).max(12).nullable().openapi({ description: "Legacy numbered avatar. No longer drawn; use avatarKey." }),
    avatarKey: z.string().nullable().openapi({ description: "Catalogue key of the avatar picture, e.g. f_braids_diya. null = show the first letter of the name" }),
    district: District.nullable(),
    calmMode: z.boolean(),
    liteMode: z.boolean().nullable().openapi({ description: "null = automatic (3 GB RAM or less)" }),
    hideFromLeaderboards: z.boolean(),
    /** True for an approved under-18 account (restricted until the 18th birthday). The app turns analytics off. */
    isMinor: z.boolean(),
    profile: ProfileAnswers.nullable(),
    roles: z.array(Role),
    deletionScheduledFor: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("Me");

/** Nicknames: 3-24 letters, digits, spaces, dot, underscore. No phone numbers or links (§18). */
export const Nickname = z
  .string()
  .trim()
  .min(3)
  .max(24)
  .regex(/^[A-Za-z0-9 ._]+$/);

/** A catalogue key of an avatar item (the key in the database catalogue, never a URL). */
export const AvatarKey = z.string().regex(/^[a-z][a-z0-9_]{2,47}$/);

export const UpdateMeBody = z
  .object({
    nickname: Nickname.optional(),
    avatarId: z.number().int().min(1).max(12).optional(),
    avatarKey: AvatarKey.optional(),
    district: District.optional(),
    calmMode: z.boolean().optional(),
    liteMode: z.boolean().nullable().optional(),
    hideFromLeaderboards: z.boolean().optional(),
  })
  .openapi("UpdateMeBody");

export const ConsentPurpose = z
  .enum(["core_service", "offers_email", "product_research", "share_with_supporters", "share_with_institution"])
  .openapi("ConsentPurpose");

export const ConsentNotice = z
  .object({
    version: z.string(),
    purposes: z.array(
      z.object({
        purpose: ConsentPurpose,
        required: z.boolean(),
        title: z.string(),
        description: z.string(),
      }),
    ),
  })
  .openapi("ConsentNotice");

export const ConsentChoicesBody = z
  .object({
    noticeVersion: z.string(),
    choices: z.array(z.object({ purpose: ConsentPurpose, granted: z.boolean() })).min(1),
  })
  .openapi("ConsentChoicesBody");

export const ConsentState = z
  .object({
    noticeVersion: z.string().nullable(),
    choices: z.array(z.object({ purpose: ConsentPurpose, granted: z.boolean(), at: z.iso.datetime() })),
  })
  .openapi("ConsentState");
