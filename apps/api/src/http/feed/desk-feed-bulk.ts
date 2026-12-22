import type { FeedApi } from "@heymey/domain/modules/feed";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import { DomainError, type Actor } from "@heymey/domain/shared";

export interface FeedBulkInput {
  action: "hide" | "restore";
  ids: string[];
  reasonShown?: string | null | undefined;
  internalNote?: string | null | undefined;
}

/**
 * Hide or restore several posts. Each post goes through the same path as a single hide (the feed supplies the trusted
 * snapshot, moderation files, decides and audits), so a bulk run is exactly many single actions, never a shortcut.
 * A post that cannot be changed is counted with its reason; the rest still go through.
 */
export async function bulkFeed(deps: { feed: FeedApi; mod: ModerationApi }, actor: Actor, input: FeedBulkInput) {
  if (input.action === "hide" && !input.reasonShown?.trim()) throw new DomainError("MODERATION_REASON_REQUIRED");
  const skipped = new Map<string, number>();
  const skip = (reason: string) => skipped.set(reason, (skipped.get(reason) ?? 0) + 1);
  let changed = 0;
  for (const id of new Set(input.ids)) {
    try {
      if (input.action === "hide") {
        const target = await deps.feed.moderationTarget("post", id);
        await deps.mod.staffHide(actor, { ...target, reasonShown: input.reasonShown as string, internalNote: input.internalNote ?? null });
      } else {
        await deps.mod.restoreTarget(actor, "post", id, input.internalNote ?? null);
      }
      changed++;
    } catch (e) {
      const code = e instanceof DomainError ? e.code : "";
      if (code === "POST_NOT_FOUND") skip("Post not found or deleted by its author");
      else if (code === "CASE_ALREADY_DECIDED") skip("Already hidden");
      else if (code === "CASE_NOT_FOUND") skip("Was not hidden by a moderator");
      else if (code === "MODERATION_REASON_REQUIRED") throw e;
      else skip("Could not be changed");
    }
  }
  return { action: input.action, changed, skipped: [...skipped].map(([reason, count]) => ({ reason, count })) };
}
