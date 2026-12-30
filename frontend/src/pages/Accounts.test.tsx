import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Accounts from "./Accounts";

const reply = (body: unknown) => new Response(JSON.stringify(body), { status: 200 });
const person = (email: string, name: string) =>
  ({ email, name, birthday: "1995-04-02", joined: "2026-12-29", on_email_list: false });

function server() {
  const calls = vi.fn(async (url: string, _init?: RequestInit) =>
    url.endsWith("/admin/accounts")
      ? reply({ accounts: [person("sam@example.com", "Sam"), person("kim@example.com", "Kim")] })
      : reply({ message: "Account deleted.", orders: [] }));
  vi.stubGlobal("fetch", calls);
  return calls;
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe("Accounts", () => {
  it("searches by name or email", async () => {
    server();
    render(<Accounts password="pw" version={0} />);
    expect(await screen.findByText("sam@example.com")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Search by name or email"), { target: { value: "kim" } });
    expect(screen.queryByText("sam@example.com")).not.toBeInTheDocument();
    expect(screen.getByText("kim@example.com")).toBeInTheDocument();
  });

  it("only deletes after you confirm, and keeps the email out of the URL", async () => {
    const calls = server();
    vi.spyOn(window, "confirm").mockReturnValueOnce(false).mockReturnValue(true);
    render(<Accounts password="pw" version={0} />);
    const button = await screen.findByRole("button", { name: "Delete sam@example.com" });
    fireEvent.click(button);
    expect(calls).toHaveBeenCalledTimes(1);
    fireEvent.click(button);
    expect(await screen.findByRole("status")).toHaveTextContent("Account deleted.");
    const [url, init] = calls.mock.calls[1];
    expect(url).toBe("/api/admin/accounts/delete");
    expect(JSON.parse(String(init!.body))).toEqual({ email: "sam@example.com" });
  });

  it("saves an edit", async () => {
    const calls = server();
    render(<Accounts password="pw" version={0} />);
    fireEvent.click(await screen.findByRole("button", { name: "Edit sam@example.com" }));
    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Sam R" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));
    await screen.findByRole("status");
    expect(JSON.parse(String(calls.mock.calls[1][1]!.body))).toEqual(
      { email: "sam@example.com", name: "Sam R", birthday: "1995-04-02" });
  });
});
