import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import App from "../App";
import Account from "./Account";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  window.history.pushState({}, "", "/");
});

const reply = (body: object, ok = true) => ({ ok, status: ok ? 200 : 401, json: async () => body });
const PHRASE = "quiet orbit silver river"; // made-up test passphrase

function fill(password: string) {
  fireEvent.change(screen.getByLabelText("Email"), { target: { value: "fan@example.com" } });
  fireEvent.change(screen.getByLabelText("Password"), { target: { value: password } });
}

describe("Account", () => {
  it("has a person icon in the top bar that goes to /signup", () => {
    render(<App />);
    expect(screen.getByRole("link", { name: "Your account" })).toHaveAttribute("href", "/signup");
  });

  it("asks you to log in or sign up", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(reply({ email: null })));
    window.history.pushState({}, "", "/signup");
    render(<App />);
    const tabs = within(await screen.findByRole("group", { name: "Choose log in or sign up" }));
    expect(tabs.getByRole("button", { name: "Sign Up" })).toHaveAttribute("aria-pressed", "true");
    expect(tabs.getByRole("button", { name: "Log In" })).toBeInTheDocument();
  });

  it("creates an account, then logs out", async () => {
    const fetchMock = vi.fn()
      .mockResolvedValueOnce(reply({ email: null }))
      .mockResolvedValueOnce(reply({ email: "fan@example.com", name: null }))
      .mockResolvedValueOnce(reply({ email: "fan@example.com", name: "Sam" }))
      .mockResolvedValueOnce(reply({}));
    vi.stubGlobal("fetch", fetchMock);
    render(<Account />);
    fireEvent.click(await screen.findByRole("button", { name: "Sign Up" }));
    fill(PHRASE);
    fireEvent.click(screen.getByRole("button", { name: "Create Account" }));
    expect(await screen.findByRole("heading", { name: "About You" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenLastCalledWith("/api/account/signup", expect.objectContaining({ method: "POST" }));
    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Sam" } });
    fireEvent.change(screen.getByLabelText("Birthday"), { target: { value: "1995-04-02" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));
    expect(await screen.findByText("fan@example.com")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "My Orders" })).toHaveAttribute("href", "/orders");
    fireEvent.click(screen.getByRole("button", { name: "Log Out" }));
    expect(await screen.findByLabelText("Email")).toBeInTheDocument();
  });

  it("stops a short password before sending it", async () => {
    const fetchMock = vi.fn().mockResolvedValue(reply({ email: null }));
    vi.stubGlobal("fetch", fetchMock);
    render(<Account />);
    fireEvent.click(await screen.findByRole("button", { name: "Sign Up" }));
    fill("short12");
    fireEvent.click(screen.getByRole("button", { name: "Create Account" }));
    expect(screen.getByRole("alert")).toHaveTextContent("at least 8 characters");
    expect(fetchMock).toHaveBeenCalledTimes(1); // only the "who am I" check
  });

  it("shows the server's message when login fails", async () => {
    vi.stubGlobal("fetch", vi.fn()
      .mockResolvedValueOnce(reply({ email: null }))
      .mockResolvedValueOnce(reply({ error: { message: "That email or password isn't right." } }, false)));
    const { container } = render(<Account />);
    fireEvent.click(await screen.findByRole("button", { name: "Log In" }));
    fill(PHRASE);
    fireEvent.submit(container.querySelector("form")!);
    expect(await screen.findByText("That email or password isn't right.")).toBeInTheDocument();
  });

  it("sends someone too young back to the start with the reason", async () => {
    vi.stubGlobal("fetch", vi.fn()
      .mockResolvedValueOnce(reply({ email: "kid@example.com", name: null }))
      .mockResolvedValueOnce(reply({ error: { code: "too_young", message: "Sorry, we can't create an account for you." } }, false)));
    render(<Account />);
    fireEvent.change(await screen.findByLabelText("Name"), { target: { value: "Kid" } });
    fireEvent.change(screen.getByLabelText("Birthday"), { target: { value: "2018-01-01" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));
    expect(await screen.findByLabelText("Email")).toBeInTheDocument();
    expect(screen.getByRole("alert")).toHaveTextContent("we can't create an account");
  });
});
