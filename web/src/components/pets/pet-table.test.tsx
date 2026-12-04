import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { PetTable } from "./pet-table";

describe("PetTable", () => {
  it("renders a 19-digit id string unchanged and no empty state", () => {
    const html = renderToStaticMarkup(
      <PetTable
        pets={[{ id: "9007199254740993123", name: "Rex <b>", status: "sold" }]}
      />,
    );
    expect(html).toContain('data-pet-id="9007199254740993123"');
    expect(html).toContain("Rex &lt;b&gt;");
    expect(html).not.toContain("pet-list-empty");
  });

  it("shows only the empty state when there are no pets", () => {
    const html = renderToStaticMarkup(<PetTable pets={[]} />);
    expect(html).toContain("pet-list-empty");
    expect(html).not.toContain('data-testid="pet-row"');
  });
});
