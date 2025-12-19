"use client";

import { FormEvent, useState } from "react";
import { useAccount, useWriteContract } from "wagmi";
import { erc20Abi, swapAbi, SWAP_ADDRESS, TOKEN_A_ADDRESS, TOKEN_B_ADDRESS } from "@/lib/contracts";
import { parseUnits } from "viem";

export function LiquidityInterface() {
  const { address } = useAccount();
  const [amountA, setAmountA] = useState("");
  const [amountB, setAmountB] = useState("");
  const [liquidity, setLiquidity] = useState("");
  const [loading, setLoading] = useState(false);
  const { writeContractAsync } = useWriteContract();

  if (!SWAP_ADDRESS || !TOKEN_A_ADDRESS || !TOKEN_B_ADDRESS) {
    return (
      <div className="card">
        <div className="mb-2 text-sm font-semibold text-slate-200">
          Liquidity
        </div>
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
        <div className="mb-2 text-sm font-semibold text-slate-200">
          Liquidity
        </div>
        <p className="text-xs text-slate-400">
          Connect your wallet to add or remove liquidity.
        </p>
      </div>
    );
  }

  async function handleAdd(e: FormEvent) {
    e.preventDefault();
    try {
      setLoading(true);
      const amountABig = parseUnits(amountA || "0", 18);
      const amountBBig = parseUnits(amountB || "0", 18);
      const deadline = BigInt(Math.floor(Date.now() / 1000) + 60 * 20);

      // Approve token A and B to the swap contract
      await writeContractAsync({
        address: TOKEN_A_ADDRESS,
        abi: erc20Abi,
        functionName: "approve",
        args: [SWAP_ADDRESS, amountABig]
      });

      await writeContractAsync({
        address: TOKEN_B_ADDRESS,
        abi: erc20Abi,
        functionName: "approve",
        args: [SWAP_ADDRESS, amountBBig]
      });

      // Call addLiquidity on swap contract
      await writeContractAsync({
        address: SWAP_ADDRESS,
        abi: swapAbi,
        functionName: "addLiquidity",
        args: [
          TOKEN_A_ADDRESS,
          TOKEN_B_ADDRESS,
          amountABig,
          amountBBig,
          address,
          deadline
        ]
      });
    } finally {
      setLoading(false);
    }
  }

  async function handleRemove(e: FormEvent) {
    e.preventDefault();
    if (!liquidity) return;
    try {
      setLoading(true);
      const liq = BigInt(liquidity);
      const deadline = BigInt(Math.floor(Date.now() / 1000) + 60 * 20);

      await writeContractAsync({
        address: SWAP_ADDRESS,
        abi: swapAbi,
        functionName: "removeLiquidity",
        args: [TOKEN_A_ADDRESS, TOKEN_B_ADDRESS, liq, address, deadline]
      });
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="card space-y-4">
      <div className="text-sm font-semibold text-slate-200">Liquidity</div>
      <form className="space-y-3" onSubmit={handleAdd}>
        <div className="grid gap-2 md:grid-cols-2">
          <div>
            <label className="mb-1 block text-xs text-slate-400">
              Amount Token A
            </label>
            <input
              className="input"
              value={amountA}
              onChange={e => setAmountA(e.target.value)}
              placeholder="1000"
            />
          </div>
          <div>
            <label className="mb-1 block text-xs text-slate-400">
              Amount Token B
            </label>
            <input
              className="input"
              value={amountB}
              onChange={e => setAmountB(e.target.value)}
              placeholder="1000"
            />
          </div>
        </div>
        <button className="btn w-full" type="submit" disabled={loading}>
          {loading ? "Submitting..." : "Add Liquidity"}
        </button>
      </form>

      <form className="space-y-3" onSubmit={handleRemove}>
        <div>
          <label className="mb-1 block text-xs text-slate-400">
            LP Tokens (liquidity)
          </label>
          <input
            className="input"
            value={liquidity}
            onChange={e => setLiquidity(e.target.value)}
            placeholder="Amount of LP tokens"
          />
        </div>
        <button className="btn w-full" type="submit" disabled={loading}>
          {loading ? "Submitting..." : "Remove Liquidity"}
        </button>
      </form>
    </div>
  );
}


