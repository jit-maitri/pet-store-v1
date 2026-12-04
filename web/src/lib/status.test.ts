import { describe, expect, it } from "vitest";
import { parseStatus } from "./status";

describe("parseStatus", () => {
  it("defaults to available when missing", () => {
    expect(parseStatus(undefined)).toBe("available");
  });
  it("falls back to available for unknown or repeated values", () => {
    expect(parseStatus("foo")).toBe("available");
    expect(parseStatus("")).toBe("available");
    expect(parseStatus(["sold", "pending"])).toBe("available");
  });
  it.each(["available", "pending", "sold"] as const)("keeps %s", (s) => {
    expect(parseStatus(s)).toBe(s);
  });
});
