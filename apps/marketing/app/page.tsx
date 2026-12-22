import Navbar from "../components/Navbar";
import Hero from "../components/Hero";
import HowItWorks from "../components/HowItWorks";
import MockupDashboard from "../components/MockupDashboard";
import OneClickSection from "../components/OneClickSection";
import ClmSection from "../components/ClmSection";
import StylesGallery from "../components/StylesGallery";
import FeaturesGrid from "../components/FeaturesGrid";
import Faq from "../components/Faq";
import Footer from "../components/Footer";
import HomeMotion from "../components/HomeMotion";
import { FAQS } from "../lib/faqs";

const HERO_POSTER =
  "https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261021_093215_b7826239-e451-4e15-b42b-d6bcf9497a32.png";

// Structured data. Only facts the page itself states: no ratings, review counts or user numbers.
const jsonLd = [
  {
    "@context": "https://schema.org",
    "@type": "MobileApplication",
    name: "HeyMey",
    url: "https://heymey.app/",
    operatingSystem: "Android",
    applicationCategory: "EducationApplication",
    description:
      "A study app for Indian government and professional exams. The official syllabus becomes a map of lamps that light as you learn and dim as you forget.",
    downloadUrl: "https://heymey.app/try",
    publisher: { "@type": "Organization", name: "HeyMey Technologies" },
    inLanguage: "en-IN",
    offers: { "@type": "Offer", price: "0", priceCurrency: "INR", description: "Free plan. HeyMey Pro is a paid upgrade." },
  },
  {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: FAQS.map((f) => ({ "@type": "Question", name: f.q, acceptedAnswer: { "@type": "Answer", text: f.a } })),
  },
];

export default function Home() {
  return (
    <main>
      <link rel="preload" as="image" href={HERO_POSTER} fetchPriority="high" />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />
      <Navbar />
      <Hero />
      <HowItWorks />
      <MockupDashboard />
      <OneClickSection />
      <ClmSection />
      <StylesGallery />
      <FeaturesGrid />
      <Faq />
      <Footer />
      <HomeMotion />
    </main>
  );
}
