import Head from "@docusaurus/Head";
import { HeroSection } from "../components/HeroSection";
import { MainSystemsSection } from "../components/MainSystemsSection";
import { FeaturesSection } from "../components/FeaturesSection";
import { ScreenshotsSection, DemoSection } from "../components/MediaSections";
import { SupportSection } from "../components/SupportSection";
import { Footer, NavBar } from "../components/Layout";
import { ReleaseNotice } from "../components/ReleaseNotice";

const DESCRIPTION =
  "Epic Online Services for Godot 4.2+: a GDExtension over the EOS C SDK with a high-level API for GDScript and C#. Accounts, lobbies, sessions, P2P multiplayer, cloud saves, achievements, stats, leaderboards and more.";

export default function App() {
  return (
    <div className="min-h-screen bg-[#030712] text-gray-200 antialiased font-[Outfit,sans-serif]">
      <Head>
        <meta name="description" content={DESCRIPTION} />
        <meta property="og:description" content={DESCRIPTION} />
      </Head>
      <NavBar />
      <main className="pt-16">
        <ReleaseNotice />
        <HeroSection />
        <MainSystemsSection />
        <FeaturesSection />
        <ScreenshotsSection />
        <DemoSection />
        <SupportSection />
      </main>
      <Footer />
    </div>
  );
}
