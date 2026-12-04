import type { Pet } from "@/lib/schemas/pet";

export type PetTableProps = { pets: Pet[] };

/** Pet rows, or the empty state (never both). Ids stay strings and are not shown. */
export function PetTable({ pets }: PetTableProps) {
  return (
    <>
      <table>
        <thead>
          <tr>
            <th scope="col">Name</th>
            <th scope="col">Status</th>
          </tr>
        </thead>
        <tbody data-testid="pet-list">
          {pets.map((pet) => (
            <tr key={pet.id} data-testid="pet-row" data-pet-id={pet.id}>
              <td data-testid="pet-row-name">{pet.name}</td>
              <td data-testid="pet-row-status">{pet.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
      {pets.length === 0 ? (
        <p data-testid="pet-list-empty" role="status">
          No pets with this status.
        </p>
      ) : null}
    </>
  );
}
