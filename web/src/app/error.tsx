"use client";

import { useRouter } from "next/navigation";
import { startTransition } from "react";

/** Shown when the list cannot load. Retry refetches on the server, then resets the boundary. */
export default function ListError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const router = useRouter();
  console.error(error);
  return (
    <main data-testid="pet-list-page">
      <h1>Pets</h1>
      <p role="alert">Could not load pets.</p>
      <button
        type="button"
        onClick={() => {
          startTransition(() => {
            router.refresh();
            reset();
          });
        }}
      >
        Try again
      </button>
    </main>
  );
}
