"use client";

import { useEffect, useRef, useState } from "react";
import { track } from "../../lib/track";
import { APK_URL, WEB_APP_URL, chooseDevice, cleanSrc, withSrc, type Device } from "../../lib/try-route";
import "./try.css";

const STEPS = [
  ["Open the file", "When the download ends, tap HeyMey.apk in your notifications or Downloads."],
  ["Allow the install", "If Android asks, turn on Allow from this source for your browser. This is a one-time step."],
  ["Tap Install, then Open", "Sign in and light your first lamp. The app tells you when an update is ready."],
] as const;

export default function TryRouter() {
  const [device, setDevice] = useState<Device | null>(null);
  const [src, setSrc] = useState<string | null>(null);
  // The visible link is also what we "press" automatically: no script-controlled location change.
  const mainLink = useRef<HTMLAnchorElement>(null);

  useEffect(() => {
    const q = new URLSearchParams(window.location.search);
    const s = cleanSrc(q.get("src"));
    const d = chooseDevice(navigator.userAgent, navigator.maxTouchPoints, q.get("to"));
    setSrc(s);
    setDevice(d);
    track("try_route", { device: d, src: s });
    // Pressing the page's own link starts the Android download (the page stays, so the steps remain visible)
    // or opens the web app for everyone else. Both targets are fixed HeyMey addresses.
    const timer = window.setTimeout(() => mainLink.current?.click(), 700);
    return () => window.clearTimeout(timer);
  }, []);

  const android = device === "android";
  const webHref = withSrc(WEB_APP_URL, src);
  const apkHref = withSrc(APK_URL, src);

  return (
    <main className="try">
      <div className="try-card">
        <img className="try-mark" src="/logo-mark.svg" alt="" width="56" height="56" />
        <h1>{android ? "Your download is starting" : "Opening HeyMey"}</h1>
        <p className="try-lead" role="status" aria-live="polite">
          {device === null
            ? "One moment."
            : android
              ? "HeyMey for Android is a file called HeyMey.apk. Nothing else to set up."
              : "Taking you to the app. On iPhone, it will show you how to keep HeyMey on your Home Screen."}
        </p>

        {device !== null && (
          <span className="try-bar" aria-hidden="true">
            <span />
          </span>
        )}

        {android && (
          <>
            <a ref={mainLink} className="try-btn" href={apkHref} onClick={() => track("apk_download_click", { from: "try", src })}>
              Download again
            </a>
            <ol className="try-steps">
              {STEPS.map(([title, body], i) => (
                <li key={title}>
                  <b>{i + 1}</b>
                  <span>
                    <strong>{title}</strong>
                    <small>{body}</small>
                  </span>
                </li>
              ))}
            </ol>
            <p className="try-note">The app is not on the Play Store yet, so Android asks before installing it.</p>
          </>
        )}

        {!android && (
          <a ref={mainLink} className="try-btn" href={webHref} onClick={() => track("try_open_web_app", { src })}>
            Open HeyMey
          </a>
        )}

        <p className="try-alt">
          {android ? (
            <a href={webHref}>Prefer the browser? Open HeyMey on the web</a>
          ) : (
            <a href="?to=android">Have an Android phone? Get the app</a>
          )}
        </p>
        <noscript>
          <p className="try-alt">
            <a href={apkHref}>Android: download the app</a> · <a href={webHref}>iPhone and computer: open HeyMey</a>
          </p>
        </noscript>
      </div>
    </main>
  );
}
