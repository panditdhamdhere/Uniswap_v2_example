"use client";

import { FormEvent, useState } from "react";
import { useAccount, useWriteContract } from "wagmi";
import { erc20Abi, swapAbi, SWAP_ADDRESS, TOKEN_A_ADDRESS, TOKEN_B_ADDRESS } from "@/lib/contracts";
import { parseUnits } from "viem";

export function SwapInterface() {
  const { address } = useAccount();
  const [amountIn, setAmountIn] = useState("");
  const [amountOutMin, setAmountOutMin] = useState("");
  const [loading, setLoading] = useState(false);
  const { writeContractAsync } = useWriteContract();

  if (!SWAP_ADDRESS || !TOKEN_A_ADDRESS || !TOKEN_B_ADDRESS) {
    return (
      <div className="card">
        <div className="mb-2 text-sm font-semibold text-slate-200">Swap</div>
        <p className="text-xs text-slate-400">
          Set{" "}
          <span className="font-mono">
            NEXT_PUBLIC_TOKEN_A_ADDRESS, NEXT_PUBLIC_TOKEN_B_ADDRESS,
            NEXT_PUBLIC_SWAP_ADDRESS
          </span>{" "}
          in <span className="font-mono">frontend/.env.local</span>.
        </p>
      </div>
    );
  }

  if (!address) {
    return (
      <div className="card">
        <div className="mb-2 text-sm font-semibold text-slate-200">Swap</div>
        <p className="text-xs text-slate-400">
          Connect your wallet to swap between Token A and Token B.
        </p>
      </div>
    );
  }

  async function handleSwap(e: FormEvent) {
    e.preventDefault();
    try {
      setLoading(true);
      const amountInBig = parseUnits(amountIn || "0", 18);
      const minOutBig = parseUnits(amountOutMin || "0", 18);
      const deadline = BigInt(Math.floor(Date.now() / 1000) + 60 * 20);

      // Approve Token A to the swap contract
      await writeContractAsync({
        address: TOKEN_A_ADDRESS,
        abi: erc20Abi,
        functionName: "approve",
        args: [SWAP_ADDRESS, amountInBig]
      });

      await writeContractAsync({
        address: SWAP_ADDRESS,
        abi: swapAbi,
        functionName: "swapTokens",
        args: [
          TOKEN_A_ADDRESS,
          TOKEN_B_ADDRESS,
          amountInBig,
          minOutBig,
          address,
          deadline
        ]
      });
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="card space-y-4">
      <div className="text-sm font-semibold text-slate-200">Swap</div>
      <form className="space-y-3" onSubmit={handleSwap}>
        <div>
          <label className="mb-1 block text-xs text-slate-400">
            Amount Token A (input)
          </label>
          <input
            className="input"
            value={amountIn}
            onChange={e => setAmountIn(e.target.value)}
            placeholder="100"
          />
        </div>
        <div>
          <label className="mb-1 block text-xs text-slate-400">
            Minimum Token B out
          </label>
          <input
            className="input"
            value={amountOutMin}
            onChange={e => setAmountOutMin(e.target.value)}
            placeholder="0"
          />
        </div>
        <button className="btn w-full" type="submit" disabled={loading}>
          {loading ? "Submitting..." : "Swap A → B"}
        </button>
      </form>
    </div>
  );
}


