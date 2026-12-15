import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Project Management Department Portal",
  description: "Private workspace for Project Management Department employees."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}