/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: false,
  poweredByHeader: false,
  compress: true,
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "d8j0ntlcm91z4.cloudfront.net",
      },
      {
        protocol: "https",
        hostname: "api.dicebear.com",
      },
    ],
  },
  eslint: {
    // ESLint is not configured for this project.
    ignoreDuringBuilds: true,
  },
  // Old and alternate legal paths. The app links to the canonical /privacy and /terms.
  async redirects() {
    const to = (source, destination) => ({ source, destination, permanent: true });
    return [
      to("/legal", "/privacy"),
      to("/legal/privacy", "/privacy"),
      to("/legal/privacy-policy", "/privacy"),
      to("/legal/terms", "/terms"),
      to("/legal/terms-of-use", "/terms"),
      to("/legal/refunds", "/refunds"),
      to("/legal/refund-policy", "/refunds"),
      to("/legal/community-guidelines", "/community-guidelines"),
      to("/legal/rules", "/rules"),
      to("/privacy-policy", "/privacy"),
      to("/terms-of-use", "/terms"),
      to("/terms-and-conditions", "/terms"),
      to("/refund-policy", "/refunds"),
      to("/guidelines", "/community-guidelines"),
    ];
  },
  async headers() {
    // Report-only first (SA-04). Next injects inline bootstrap scripts, so script-src needs 'unsafe-inline' until a
    // nonce middleware exists. To enforce: change the header key below to "Content-Security-Policy" after a week of clean
    // browser reports (see docs/runbooks/csp.md).
    const csp = [
      "default-src 'self'",
      "script-src 'self' 'unsafe-inline'",
      "style-src 'self' 'unsafe-inline'",
      "img-src 'self' data: blob: https://d8j0ntlcm91z4.cloudfront.net https://api.dicebear.com",
      "font-src 'self' data:",
      "connect-src 'self' https://vitals.vercel-insights.com",
      "media-src 'self' blob:",
      "object-src 'none'",
      "base-uri 'self'",
      "form-action 'self'",
      "frame-ancestors 'none'",
    ].join("; ");
    const immutable = [
      { key: "Cache-Control", value: "public, max-age=31536000, immutable" },
    ];
    return [
      { source: "/:path*", headers: [{ key: "Content-Security-Policy-Report-Only", value: csp }] },
      // Android checks this file for passkeys and app links: JSON, no redirect, cached briefly so a fix lands fast.
      {
        source: "/.well-known/assetlinks.json",
        headers: [
          { key: "Content-Type", value: "application/json" },
          { key: "Cache-Control", value: "public, max-age=300" },
        ],
      },
      { source: "/rive/:path*", headers: immutable },
      { source: "/fonts/:path*", headers: immutable },
      { source: "/images/:path*", headers: immutable },
      { source: "/icons/:path*", headers: immutable },
    ];
  },
  webpack: (config) => {
    config.experiments = { ...config.experiments, asyncWebAssembly: true };
    return config;
  },
};

export default nextConfig;
