"use client";

import { useEffect } from "react";

/** Starts the home page's scroll and motion layer after first paint. Renders nothing. */
export default function HomeMotion() {
  useEffect(() => {
    let lenisInstance: any = null;
    let cancelled = false;
    // GSAP, ScrollTrigger and Lenis load as a separate chunk after first paint.
    const timer = setTimeout(() => {
      import("../lib/animations").then((m) => {
        if (!cancelled) lenisInstance = m.initAllAnimations();
      });
    }, 50);
    return () => {
      cancelled = true;
      clearTimeout(timer);
      if (lenisInstance && typeof lenisInstance.destroy === "function") lenisInstance.destroy();
    };
  }, []);
  return null;
}
