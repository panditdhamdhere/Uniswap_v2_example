import { TokenInfo } from "@/components/TokenInfo";
import { LiquidityInterface } from "@/components/LiquidityInterface";
import { SwapInterface } from "@/components/SwapInterface";

export default function HomePage() {
  return (
    <div className="space-y-6">
      <section className="grid gap-4 md:grid-cols-[2fr,3fr]">
        <TokenInfo />
        <SwapInterface />
      </section>
      <section>
        <LiquidityInterface />
      </section>
      <section className="card text-xs text-slate-400">
        <div className="mb-1 text-sm font-semibold text-slate-200">
          Configuration
        </div>
        <p>
          Make sure you have deployed the contracts using{" "}
          <span className="font-mono">script/Deploy.s.sol</span> and then set
          the following environment variables in{" "}
          <span className="font-mono">frontend/.env.local</span>:
        </p>
        <ul className="mt-2 list-disc pl-5">
          <li>
            <span className="font-mono">NEXT_PUBLIC_TOKEN_A_ADDRESS</span>
          </li>
          <li>
            <span className="font-mono">NEXT_PUBLIC_TOKEN_B_ADDRESS</span>
          </li>
          <li>
            <span className="font-mono">NEXT_PUBLIC_SWAP_ADDRESS</span>
          </li>
        </ul>
      </section>
    </div>
  );
}


