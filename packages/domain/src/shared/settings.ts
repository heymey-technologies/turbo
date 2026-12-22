/**
 * Runtime settings that staff edit in Desk (liveops owns the table). Modules read them through this port with the
 * value they would use anyway as the fallback, so a missing row or a bad value never breaks a request.
 */
export interface SettingsPort {
  int(key: string, fallback: number): Promise<number>;
  text(key: string, fallback: string): Promise<string>;
}

/** Always the fallback: for tests and for modules built without a settings store. */
export const codeDefaults: SettingsPort = {
  int: async (_key, fallback) => fallback,
  text: async (_key, fallback) => fallback,
};
