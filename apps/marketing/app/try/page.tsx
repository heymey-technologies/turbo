import type { Metadata } from "next";
import TryRouter from "../../components/try/TryRouter";

export const metadata: Metadata = {
  title: "Get HeyMey",
  description: "Opens HeyMey for your phone: the Android app, or the web app on iPhone.",
  robots: { index: false },
};

export default function TryPage() {
  return <TryRouter />;
}
