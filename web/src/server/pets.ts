import "server-only";
import { z } from "zod";
import { Pet, type PetStatus } from "@/lib/schemas/pet";
import { apiFetch } from "@/server/api";

/** Pets with one status, newest first (the API orders them). Throws if the API is unreachable or replies badly, so `error.tsx` shows. */
export async function listPetsByStatus(status: PetStatus): Promise<Pet[]> {
  const res = await apiFetch(
    `/pet/findByStatus?status=${encodeURIComponent(status)}`,
  );
  if (!res.ok) throw new Error(`Pet list failed with ${String(res.status)}`);
  return z.array(Pet).parse(await res.json());
}
