import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  window.history.pushState({}, "", "/");
});

const reply = (body: object, status = 200) => ({ ok: status === 200, status, json: async () => body });
const ME = { email: "fan@example.com", name: "Sam", birthday: "1995-04-02", can_change_birthday: true };

function open(...replies: object[]) {
  const fetchMock = vi.fn();
  replies.forEach((one) => fetchMock.mockResolvedValueOnce(one));
  vi.stubGlobal("fetch", fetchMock);
  window.history.pushState({}, "", "/privacy-choices");
  render(<App />);
  return fetchMock;
}

describe("Your Privacy Choices", () => {
  it("is linked beside the copyright line with its icon", () => {
    render(<App />);
    const link = screen.getByRole("link", { name: "Your Privacy Choices" });
    expect(link).toHaveAttribute("href", "/privacy-choices");
    expect(link.querySelector("svg.privacy-icon")).not.toBeNull();
  });

  it("asks a visitor to log in", async () => {
    open(reply({}, 401));
    expect(await screen.findByRole("link", { name: "Log In or Sign Up" })).toBeInTheDocument();
  });

  it("shows your information and stops emails", async () => {
    const fetchMock = open(reply(ME), reply({}));
    expect(await screen.findByLabelText("Email")).toHaveValue("fan@example.com");
    expect(screen.getByLabelText("Birthday")).toHaveValue("1995-04-02");
    fireEvent.click(screen.getByRole("button", { name: "Stop Emails" }));
    expect(await screen.findByText("You won't get emails from our list.")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenLastCalledWith("/api/account/unsubscribe", expect.objectContaining({ method: "POST" }));
  });

  it("only deletes after the password is entered", async () => {
    const fetchMock = open(reply(ME), reply({}));
    fireEvent.click(await screen.findByRole("button", { name: "Delete My Account" }));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    fireEvent.change(screen.getByLabelText("Enter your password to confirm"), { target: { value: "orbit-88" } });
    fireEvent.click(screen.getByRole("button", { name: "Yes, Delete It" }));
    expect(await screen.findByText("Your account has been deleted.")).toBeInTheDocument();
  });
});
