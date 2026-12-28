import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import EmailList from "./EmailList";

const reply = (body: unknown) => new Response(JSON.stringify(body), { status: 200 });

function server(emails = ["a@example.com", "b@example.com"]) {
  const calls = vi.fn(async (url: string, _init?: RequestInit) =>
    url.endsWith("/admin/subscribers") ? reply({ emails, live: false }) : reply({ sent: 2, failed: 0, live: false }));
  vi.stubGlobal("fetch", calls);
  return calls;
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

const write = () => {
  fireEvent.change(screen.getByLabelText("Subject"), { target: { value: "New drop" } });
  fireEvent.change(screen.getByLabelText("Message"), { target: { value: "It's here." } });
};

describe("EmailList", () => {
  it("lists subscribers and only sends after you confirm the number", async () => {
    const calls = server();
    const confirm = vi.spyOn(window, "confirm").mockReturnValueOnce(false).mockReturnValue(true);
    render(<EmailList password="pw" version={0} />);
    expect(await screen.findByText("a@example.com")).toBeInTheDocument();
    write();
    const send = screen.getByRole("button", { name: "Send to everyone (2)" });
    fireEvent.click(send);
    expect(confirm).toHaveBeenCalledWith(expect.stringContaining("to 2 people"));
    expect(calls).toHaveBeenCalledTimes(1); // said no: only the list was loaded
    fireEvent.click(send);
    expect(await screen.findByRole("status")).toHaveTextContent("Sent to 2.");
    const sent = calls.mock.calls.find(([url]) => url.endsWith("/newsletter/send"))!;
    expect(JSON.parse(String(sent[1]!.body))).toEqual({ subject: "New drop", body: "It's here.", expected_count: 2 });
    await waitFor(() => expect(screen.getByLabelText("Subject")).toHaveValue(""));
  });

  it("can't send to an empty list", async () => {
    server([]);
    render(<EmailList password="pw" version={0} />);
    write();
    expect(await screen.findByRole("button", { name: "Send to everyone (0)" })).toBeDisabled();
  });
});
