"use client";

import { track } from "../lib/track";
import React, { useCallback, useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import "./get-app.css";

const WEB_APP = "https://app.heymey.app";

type Platform = "android" | "ios" | "other";

function detect(): { platform: Platform; safari: boolean } {
  if (typeof navigator === "undefined") return { platform: "other", safari: false };
  const ua = navigator.userAgent || "";
  // iPadOS 13+ reports itself as a Mac; touch points give it away.
  const ios = /iPhone|iPad|iPod/i.test(ua) || (/Macintosh/i.test(ua) && navigator.maxTouchPoints > 1);
  if (ios) return { platform: "ios", safari: !/CriOS|FxiOS|EdgiOS|OPiOS|GSA|Instagram|FBAN|FBAV/i.test(ua) };
  if (/Android/i.test(ua)) return { platform: "android", safari: false };
  return { platform: "other", safari: false };
}

/**
 * "Get App": Android downloads the APK straight from heymey.app/download/android (the source stays on the server);
 * iPhone and iPad open a glass dialog that walks through adding app.heymey.app to the Home Screen;
 * computers get a dialog with a QR code: HeyMey is a phone app only, there is no desktop version.
 */
export function GetAppLink({
  className,
  children,
  onNavigate,
}: {
  className?: string;
  children: React.ReactNode;
  onNavigate?: () => void;
}) {
  const [open, setOpen] = useState<"ios" | "desktop" | null>(null);
  const [safari, setSafari] = useState(true);

  const onClick = useCallback(
    (e: React.MouseEvent<HTMLAnchorElement>) => {
      const d = detect();
      track("get_app_click", { platform: d.platform });
      onNavigate?.();
      e.preventDefault();
      if (d.platform === "android") {
        track("apk_download_click", { from: "get_app" });
        window.location.href = "/download/android";
      } else if (d.platform === "ios") {
        setSafari(d.safari);
        setOpen("ios");
      } else {
        setOpen("desktop");
      }
    },
    [onNavigate],
  );

  return (
    <>
      <a href="/download/android" className={className} onClick={onClick}>
        {children}
      </a>
      {open === "ios" ? <IosInstallDialog safari={safari} onClose={() => setOpen(null)} /> : null}
      {open === "desktop" ? <DesktopDialog onClose={() => setOpen(null)} /> : null}
    </>
  );
}

function IosInstallDialog({ safari, onClose }: { safari: boolean; onClose: () => void }) {
  const closeRef = useRef<HTMLButtonElement>(null);
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    closeRef.current?.focus();
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener("keydown", onKey);
    };
  }, [onClose]);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(WEB_APP);
      setCopied(true);
    } catch {
      setCopied(false);
    }
  };

  return createPortal(
    <div className="hm-ios" role="presentation" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div className="hm-ios__card" role="dialog" aria-modal="true" aria-labelledby="hm-ios-title">
        <button ref={closeRef} type="button" className="hm-ios__close" aria-label="Close" onClick={onClose}>
          <svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true">
            <path d="M1 1l12 12M13 1L1 13" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
          </svg>
        </button>

        <img className="hm-ios__mark" src="/wordmark.svg" alt="HeyMey" height={28} />
        <h2 id="hm-ios-title" className="hm-ios__title">
          Add HeyMey to your <em>Home Screen</em>
        </h2>
        <p className="hm-ios__lead">
          It opens full screen with its own icon, just like an app. No App Store needed.
        </p>

        {safari ? null : (
          <p className="hm-ios__note">
            This only works in <strong>Safari</strong>. Copy the link, open Safari and paste it.
          </p>
        )}

        <ol className="hm-ios__steps">
          <li>
            <span className="hm-ios__num">1</span>
            <span>
              Open <strong>app.heymey.app</strong> in Safari
            </span>
          </li>
          <li>
            <span className="hm-ios__num">2</span>
            <span>
              Tap the <strong>Share</strong> button
              <svg className="hm-ios__ico" width="18" height="18" viewBox="0 0 24 24" aria-label="Share icon">
                <path d="M12 3v12M7.5 7.5L12 3l4.5 4.5" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
                <path d="M6 11H5a1 1 0 00-1 1v8a1 1 0 001 1h14a1 1 0 001-1v-8a1 1 0 00-1-1h-1" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
              </svg>
            </span>
          </li>
          <li>
            <span className="hm-ios__num">3</span>
            <span>
              Choose <strong>Add to Home Screen</strong>
              <svg className="hm-ios__ico" width="18" height="18" viewBox="0 0 24 24" aria-label="Add icon">
                <rect x="3.5" y="3.5" width="17" height="17" rx="4" fill="none" stroke="currentColor" strokeWidth="1.8" />
                <path d="M12 8v8M8 12h8" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
              </svg>
            </span>
          </li>
          <li>
            <span className="hm-ios__num">4</span>
            <span>
              Tap <strong>Add</strong>. HeyMey is on your Home Screen.
            </span>
          </li>
        </ol>

        <div className="hm-ios__actions">
          {safari ? (
            <a className="hm-ios__primary" href={WEB_APP} target="_blank" rel="noopener">
              Open app.heymey.app
            </a>
          ) : (
            <button type="button" className="hm-ios__primary" onClick={copy}>
              {copied ? "Link copied" : "Copy the link"}
            </button>
          )}
          <button type="button" className="hm-ios__secondary" onClick={onClose}>
            Not now
          </button>
        </div>
      </div>
    </div>,
    document.body,
  );
}

/** Computers: HeyMey is a phone app. Scan to get it on Android or iPhone. */
function DesktopDialog({ onClose }: { onClose: () => void }) {
  const closeRef = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    closeRef.current?.focus();
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener("keydown", onKey);
    };
  }, [onClose]);

  return createPortal(
    <div className="hm-ios" role="presentation" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div className="hm-ios__card hm-ios__card--qr" role="dialog" aria-modal="true" aria-labelledby="hm-qr-title">
        <button ref={closeRef} type="button" className="hm-ios__close" aria-label="Close" onClick={onClose}>
          <svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true">
            <path d="M1 1l12 12M13 1L1 13" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
          </svg>
        </button>
        <img className="hm-ios__mark" src="/wordmark.svg" alt="HeyMey" height={28} />
        <h2 id="hm-qr-title" className="hm-ios__title">
          HeyMey lives on your <em>phone</em>
        </h2>
        <p className="hm-ios__lead">
          Scan this with your phone camera. Android gets the app; iPhone adds it to the Home Screen.
        </p>
        <div className="hm-ios__qr">
          <img src="/qr-heymey.svg" alt="QR code that opens heymey.app on your phone" width={200} height={200} />
        </div>
        <p className="hm-ios__hint">Or open heymey.app in your phone's browser.</p>
        <div className="hm-ios__actions">
          <button type="button" className="hm-ios__secondary" onClick={onClose}>
            Close
          </button>
        </div>
      </div>
    </div>,
    document.body,
  );
}
