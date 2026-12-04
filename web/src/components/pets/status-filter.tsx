"use client";

import { useRouter } from "next/navigation";
import { STATUSES } from "@/lib/status";
import type { PetStatus } from "@/lib/schemas/pet";

export type StatusFilterProps = { value: PetStatus };

/** Status select; the URL is the source of truth, so a change just navigates. */
export function StatusFilter({ value }: StatusFilterProps) {
  const router = useRouter();
  return (
    <label>
      Status
      <select
        data-testid="status-filter"
        value={value}
        onChange={(e) => {
          router.push(`/?status=${e.target.value}`);
        }}
      >
        {STATUSES.map((s) => (
          <option key={s} value={s}>
            {s}
          </option>
        ))}
      </select>
    </label>
  );
}
