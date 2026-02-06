"use client";

import { useState } from "react";
import { Address } from "@scaffold-ui/components";
import type { NextPage } from "next";
import { formatUnits } from "viem";
import { useAccount } from "wagmi";
import { useScaffoldReadContract, useScaffoldWriteContract, useScaffoldEventHistory } from "~~/hooks/scaffold-eth";

const formatClawd = (v: bigint | undefined): string => {
  if (!v) return "0";
  const n = parseFloat(formatUnits(v, 18));
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(2)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return n.toFixed(0);
};

const Home: NextPage = () => {
  const { address } = useAccount();
  const { data: totalBurned } = useScaffoldReadContract({ contractName: "CLAWDBadge", functionName: "totalBurned" });
  const { data: nextTokenId } = useScaffoldReadContract({ contractName: "CLAWDBadge", functionName: "nextTokenId" });
  const { data: nextBadgeTypeId } = useScaffoldReadContract({ contractName: "CLAWDBadge", functionName: "nextBadgeTypeId" });

  const { data: mintEvents } = useScaffoldEventHistory({
    contractName: "CLAWDBadge", eventName: "BadgeMinted", fromBlock: 0n, watch: true,
  });

  const badges = (mintEvents || []).map(e => ({
    tokenId: Number((e.args as any).tokenId || 0),
    to: (e.args as any).to,
    typeId: Number((e.args as any).typeId || 0),
  })).reverse();

  return (
    <div className="flex flex-col items-center grow pt-6 px-4 pb-12">
      <div className="w-full max-w-xl">
        <div className="text-center mb-8">
          <h1 className="text-5xl mb-4">🏅</h1>
          <h2 className="text-3xl font-bold mb-2">CLAWD Badge</h2>
          <p className="opacity-60">Soulbound achievement badges. 10K burned per mint.</p>
        </div>

        <div className="grid grid-cols-3 gap-3 mb-6">
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold">{nextTokenId?.toString() || "0"}</p>
            <p className="text-xs opacity-60">Badges</p>
          </div>
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold">{nextBadgeTypeId?.toString() || "0"}</p>
            <p className="text-xs opacity-60">Types</p>
          </div>
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold text-error">{formatClawd(totalBurned)}</p>
            <p className="text-xs opacity-60">Burned 🔥</p>
          </div>
        </div>

        {badges.length === 0 ? (
          <div className="bg-base-200 rounded-2xl p-12 text-center opacity-40">
            <p className="text-4xl mb-2">🏅</p><p>No badges minted yet.</p>
          </div>
        ) : (
          <div className="space-y-3">
            {badges.map(b => (
              <div key={b.tokenId} className="bg-base-200 rounded-xl p-4 flex justify-between items-center">
                <div>
                  <span className="font-bold">Badge #{b.tokenId}</span>
                  <span className="text-xs opacity-40 ml-2">Type {b.typeId}</span>
                </div>
                <Address address={b.to} />
              </div>
            ))}
          </div>
        )}

        <div className="mt-8 text-center text-sm opacity-40">
          <p>Badges are soulbound (non-transferable).</p>
          <p>Each badge costs 10K CLAWD (burned forever).</p>
        </div>
      </div>
    </div>
  );
};

export default Home;
