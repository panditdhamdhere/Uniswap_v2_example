"use client";

import { useAccount, useReadContract } from "wagmi";
import { erc20Abi, TOKEN_A_ADDRESS, TOKEN_B_ADDRESS } from "@/lib/contracts";
import { formatUnits } from "viem";

function TokenCard({
  label,
  address
}: {
  label: string;
  address: `0x${string}` | undefined;
}) {
  const { address: user } = useAccount();

  const { data: name } = useReadContract({
    address,
    abi: erc20Abi,
    functionName: "name",
    query: { enabled: !!address }
  });

  const { data: symbol } = useReadContract({
    address,
    abi: erc20Abi,
    functionName: "symbol",
    query: { enabled: !!address }
  });

  const { data: decimals } = useReadContract({
    address,
    abi: erc20Abi,
    functionName: "decimals",
    query: { enabled: !!address }
  });

  const { data: totalSupply } = useReadContract({
    address,
    abi: erc20Abi,
    functionName: "totalSupply",
    query: { enabled: !!address }
  });

  const { data: balance } = useReadContract({
    address,
    abi: erc20Abi,
    functionName: "balanceOf",
    args: user ? [user] : undefined,
    query: { enabled: !!address && !!user }
  });

  if (!address) {
    return (
      <div className="card">
        <div className="mb-2 text-sm font-semibold text-slate-200">
          {label}
        </div>
        <p className="text-xs text-slate-400">
          Set <span className="font-mono">NEXT_PUBLIC_{label}_ADDRESS</span> in
          your frontend <span className="font-mono">.env.local</span>.
        </p>
      </div>
    );
  }

  const dec = typeof decimals === "number" ? decimals : Number(decimals ?? 18);

  return (
    <div className="card space-y-2">
      <div className="flex items-center justify-between gap-2">
        <div className="text-sm font-semibold text-slate-200">{label}</div>
        <div className="rounded-full bg-emerald-500/10 px-2 py-0.5 text-[10px] font-medium text-emerald-400">
          {symbol ?? "…"}
        </div>
      </div>
      <div className="space-y-1 text-xs text-slate-400">
        <div>
          <span className="text-slate-500">Address:</span>{" "}
          <span className="font-mono text-[10px]">{address}</span>
        </div>
        <div>
          <span className="text-slate-500">Name:</span> {name ?? "…"}
        </div>
        <div>
          <span className="text-slate-500">Total supply:</span>{" "}
          {totalSupply != null ? formatUnits(totalSupply as bigint, dec) : "…"}
        </div>
        {user && (
          <div>
            <span className="text-slate-500">Your balance:</span>{" "}
            {balance != null ? formatUnits(balance as bigint, dec) : "…"}
          </div>
        )}
      </div>
    </div>
  );
}

export function TokenInfo() {
  return (
    <div className="grid gap-4 md:grid-cols-2">
      <TokenCard label="TOKEN_A" address={TOKEN_A_ADDRESS} />
      <TokenCard label="TOKEN_B" address={TOKEN_B_ADDRESS} />
    </div>
  );
}


