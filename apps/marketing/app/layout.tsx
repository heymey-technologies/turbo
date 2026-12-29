import type { Metadata, Viewport } from "next";
import Script from "next/script";
import "./globals.css";

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#ffffff",
};

export const metadata: Metadata = {
  metadataBase: new URL("https://heymey.app"),
  title: "HeyMey: study app for TNPSC, TN TET, TRB, SSC CGL, RRB NTPC, UPSC and UGC NET",
  description:
    "Study for TNPSC Groups 1, 2, 2A and 4, TN TET, TN TRB, SSC CGL, RRB NTPC, UPSC CSE and UGC NET. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
  keywords: ["exam preparation app", "TNPSC Group 4", "TNPSC Group 2", "TNPSC Group 2A", "TNPSC Group 1", "TN TET", "TN TRB", "SSC CGL", "RRB NTPC", "UPSC preparation", "UGC NET", "mock tests", "previous year question papers", "study planner"],
  alternates: { canonical: "/" },
  icons: {
    icon: "/favicon.svg",
  },
  openGraph: {
    title: "HeyMey: study app for TNPSC, TN TET, TRB, SSC CGL, RRB NTPC, UPSC and UGC NET",
    description:
      "HeyMey is a study app for Indian government and teaching exams: TNPSC Groups 1, 2, 2A and 4, TN TET, TN TRB, SSC CGL, RRB NTPC, UPSC CSE and UGC NET. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
    url: "https://heymey.app/",
    siteName: "HeyMey",
    locale: "en_IN",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
    title: "HeyMey: study app for TNPSC, TN TET, TRB, SSC CGL, RRB NTPC, UPSC and UGC NET",
    description:
      "HeyMey is a study app for Indian government and teaching exams: TNPSC Groups 1, 2, 2A and 4, TN TET, TN TRB, SSC CGL, RRB NTPC, UPSC CSE and UGC NET. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
  },
};

const FONT_CSS =
  "https://fonts.googleapis.com/css2?family=Geist:wght@300;400;500;600;700&family=Nunito:wght@600;800;900&family=Inter+Tight:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500&display=swap";
const FONT_LOADER = `(function(){var l=document.createElement("link");l.rel="stylesheet";l.href=${JSON.stringify(FONT_CSS)};document.head.appendChild(l)})();`;

const siteLd = [
  {
    "@context": "https://schema.org",
    "@type": "Organization",
    name: "HeyMey Technologies",
    url: "https://heymey.app",
    logo: "https://heymey.app/logo.svg",
  },
  {
    "@context": "https://schema.org",
    "@type": "WebSite",
    name: "HeyMey",
    url: "https://heymey.app",
    inLanguage: "en-IN",
  },
];

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className="lenis">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link rel="preconnect" href="https://d8j0ntlcm91z4.cloudfront.net" crossOrigin="anonymous" />
        {/* The font stylesheet loads without blocking first paint (display=swap shows text at once). */}
        <script dangerouslySetInnerHTML={{ __html: FONT_LOADER }} />
        <noscript>
          <link href={FONT_CSS} rel="stylesheet" />
        </noscript>
        <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(siteLd) }} />
      </head>
      <body>
        {children}
        {/* Vercel Web Analytics: page views only, no cookies, no personal data. */}
        <Script id="vercel-analytics-init" strategy="afterInteractive">
          {"window.va=window.va||function(){(window.vaq=window.vaq||[]).push(arguments)};"}
        </Script>
        <Script src="/_vercel/insights/script.js" strategy="afterInteractive" defer />
      </body>
    </html>
  );
}
