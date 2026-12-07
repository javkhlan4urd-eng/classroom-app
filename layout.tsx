import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Хүүхдийн хөгжлийн ажиглалт, тэмдэглэлийн систем",
  description: "Цэцэрлэгийн багш нарт зориулсан хүүхдийн хөгжлийг хянах систем",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="mn">
      <body>{children}</body>
    </html>
  );
}
