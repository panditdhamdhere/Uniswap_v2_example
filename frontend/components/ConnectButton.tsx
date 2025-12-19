"use client";

import { useAccount, useConnect, useDisconnect } from "wagmi";

export function ConnectButton() {
  const { address, isConnected } = useAccount();
  const { connect, connectors, isPending, error: connectError } = useConnect();
  const { disconnect } = useDisconnect();

  if (isConnected && address) {
    return (
      <div className="flex items-center gap-2">
        <button
          className="btn text-xs sm:text-sm"
          onClick={() => disconnect()}
          type="button"
        >
          Disconnect {address.slice(0, 6)}…{address.slice(-4)}
        </button>
      </div>
    );
  }

  const primaryConnector = connectors[0];

  return (
    <div className="flex flex-col items-end gap-1">
      <button
        className="btn text-xs sm:text-sm"
        onClick={() =>
          connect(
            primaryConnector ? { connector: primaryConnector } : undefined
          )
        }
        disabled={isPending || !primaryConnector}
        type="button"
      >
        {isPending ? "Connecting..." : "Connect Wallet"}
      </button>
      {connectError && (
        <span className="max-w-xs text-right text-[10px] text-red-400">
          {connectError.message}
        </span>
      )}
    </div>
  );
}


