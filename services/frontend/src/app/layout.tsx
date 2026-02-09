import type { Metadata } from "next";
import { IBM_Plex_Mono, Space_Grotesk } from "next/font/google";
import "./globals.css";

const headingFont = Space_Grotesk({
	variable: "--font-heading",
	subsets: ["latin"],
});

const monoFont = IBM_Plex_Mono({
	variable: "--font-mono",
	weight: ["400", "500"],
	subsets: ["latin"],
});

export const metadata: Metadata = {
	title: "Starter Default Frontend",
	description: "Cloudflare-first Next.js starter frontend",
};

export default function RootLayout({
	children,
}: Readonly<{
	children: React.ReactNode;
}>) {
	return (
		<html lang="en">
			<head />
			<body className={`${headingFont.variable} ${monoFont.variable}`}>{children}</body>
		</html>
	);
}
