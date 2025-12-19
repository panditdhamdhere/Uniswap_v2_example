import "./globals.css";
import type { ReactNode } from "react";
import { Inter } from "next/font/google";
import { WagmiProviders } from "@/components/WagmiProviders";
import { ConnectButton } from "@/components/ConnectButton";

const inter = Inter({ subsets: ["latin"] });

export const metadata = {
  title: "Uniswap V2 – Base Sepolia",
  description: "Frontend to interact with ERC20 tokens and UniswapV2Swap on Base Sepolia"
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <WagmiProviders>
          <div className="min-h-screen bg-gradient-to-b from-slate-950 via-slate-950 to-slate-900">
            <header className="border-b border-border bg-slate-950/80 backdrop-blur-md">
              <div className="mx-auto flex max-w-5xl items-center justify-between px-4 py-3">
                <div className="flex items-center gap-2">
                  <div className="h-8 w-8 rounded-xl bg-emerald-500/10 ring-1 ring-emerald-500/40" />
                  <div>
                    <div className="text-sm font-semibold text-slate-100">
                      Uniswap V2 – Base Sepolia
                    </div>
                    <div className="text-xs text-slate-400">
                      ERC20TokenA / ERC20TokenB / UniswapV2Swap
                    </div>
                  </div>
                </div>
                <ConnectButton />
              </div>
            </header>
            <main className="mx-auto max-w-5xl px-4 py-6">{children}</main>
          </div>
        </WagmiProviders>
      </body>
    </html>
  );
}



