/**
 * Path N Cursor OAuth bodies — parked skeleton.
 *
 * MUST NOT live under `.pi/extensions/` (pi auto-loads every `*.ts` there).
 * Settings-omit is not unload. Keep this file only under `.xbgst/skeletons/`.
 * Do not list in `.pi/settings.json`. Do not fire login unless
 * `PI_CURSOR_OAUTH_FIRE=1` (default throws `E-browser not unparked`).
 *
 * Grant: pi-owned verifier/challenge/uuid; hosted
 * `https://cursor.com/loginDeepControl?challenge=&uuid=&mode=login&redirectTarget=cli`;
 * poll `GET https://api2.cursor.sh/auth/poll?uuid=&verifier=`; persist
 * `{access, refresh, expires}` with expires = JWT `exp` seconds × 1000 − 5m
 * (fallback `Date.now()+50d` if unparsable). Never slurp
 * `~/.config/cursor/auth.json` or Origin `credentials.json`.
 * Refresh invent (Origin Rosetta): `POST https://api2.cursor.sh/oauth/token`
 * JSON `{grant_type:refresh_token, refresh_token}` → snake `access_token`.
 * E-cursor-stream deferred (ConnectRPC vs wrap).
 */
import { createHash, randomBytes, randomUUID } from "node:crypto";
import type { OAuthCredentials, OAuthLoginCallbacks } from "@earendil-works/pi-ai";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const E_BROWSER_PARKED = "E-browser not unparked";
const MAX_POLL_ATTEMPTS = 150;
const MAX_CONSECUTIVE_ERRORS = 3;
const FIVE_MIN_MS = 5 * 60 * 1000;
const FIFTY_DAYS_MS = 50 * 24 * 60 * 60 * 1000;

function requireFire(): void {
	if (process.env.PI_CURSOR_OAUTH_FIRE !== "1") {
		throw new Error(E_BROWSER_PARKED);
	}
}

function base64url(buf: Buffer): string {
	return buf.toString("base64").replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

function apiBase(): string {
	return process.env.CURSOR_API_BASE_URL || process.env.CURSOR_API_ENDPOINT || "https://api2.cursor.sh";
}

function websiteBase(): string {
	return process.env.CURSOR_WEBSITE_URL || "https://cursor.com";
}

function mintLoginParams(): { verifier: string; challenge: string; uuid: string } {
	const verifier = base64url(randomBytes(32));
	const challenge = base64url(createHash("sha256").update(verifier).digest());
	const uuid = randomUUID();
	return { verifier, challenge, uuid };
}

function expiresFromAccess(access: string): number {
	try {
		const payload = access.split(".")[1];
		if (!payload) return Date.now() + FIFTY_DAYS_MS;
		const json = JSON.parse(Buffer.from(payload, "base64url").toString("utf8")) as { exp?: unknown };
		if (typeof json.exp === "number") {
			return json.exp * 1000 - FIVE_MIN_MS;
		}
	} catch {
		/* fallback */
	}
	return Date.now() + FIFTY_DAYS_MS;
}

function sleep(ms: number, signal?: AbortSignal): Promise<void> {
	return new Promise((resolve, reject) => {
		if (signal?.aborted) {
			reject(signal.reason ?? new Error("aborted"));
			return;
		}
		const t = setTimeout(resolve, ms);
		const onAbort = () => {
			clearTimeout(t);
			reject(signal?.reason ?? new Error("aborted"));
		};
		signal?.addEventListener("abort", onAbort, { once: true });
	});
}

async function pollForTokens(
	uuid: string,
	verifier: string,
	signal?: AbortSignal,
): Promise<{ accessToken: string; refreshToken: string }> {
	const base = apiBase();
	let consecutiveErrors = 0;

	for (let n = 0; n < MAX_POLL_ATTEMPTS; n++) {
		if (signal?.aborted) {
			throw signal.reason ?? new Error("aborted");
		}
		try {
			const res = await fetch(`${base}/auth/poll?uuid=${uuid}&verifier=${verifier}`, {
				method: "GET",
				headers: { "Content-Type": "application/json" },
				signal,
			});

			if (res.status === 404) {
				consecutiveErrors = 0;
			} else if (res.status === 403) {
				let body: { error?: string } | undefined;
				try {
					body = (await res.json()) as { error?: string };
				} catch {
					body = undefined;
				}
				if (body?.error === "sign_in_policy_violation") {
					throw new Error(
						"Sign-in on this device is restricted by your organization's device policy. Sign in with an allowed account to continue.",
					);
				}
				consecutiveErrors++;
				if (consecutiveErrors >= MAX_CONSECUTIVE_ERRORS) {
					throw new Error("Login failed or timed out. Please try again.");
				}
			} else if (!res.ok) {
				consecutiveErrors++;
				if (consecutiveErrors >= MAX_CONSECUTIVE_ERRORS) {
					throw new Error("Login failed or timed out. Please try again.");
				}
			} else {
				const m = (await res.json()) as Record<string, unknown>;
				if (
					typeof m === "object" &&
					m !== null &&
					"accessToken" in m &&
					"refreshToken" in m
				) {
					return {
						accessToken: String(m.accessToken),
						refreshToken: String(m.refreshToken),
					};
				}
				throw new Error("Login failed or timed out. Please try again.");
			}
		} catch (err) {
			if (err instanceof Error && err.message.includes("device policy")) {
				throw err;
			}
			if (err instanceof Error && err.message.startsWith("Login failed")) {
				throw err;
			}
			if (signal?.aborted) {
				throw err;
			}
			consecutiveErrors++;
			if (consecutiveErrors >= MAX_CONSECUTIVE_ERRORS) {
				throw new Error("Login failed or timed out. Please try again.");
			}
		}

		const delay = Math.min(1000 * 1.2 ** n, 10000);
		await sleep(delay, signal);
	}

	throw new Error("Login failed or timed out. Please try again.");
}

async function loginCursor(callbacks: OAuthLoginCallbacks): Promise<OAuthCredentials> {
	requireFire();

	const { verifier, challenge, uuid } = mintLoginParams();
	const url =
		`${websiteBase()}/loginDeepControl` +
		`?challenge=${challenge}&uuid=${uuid}&mode=login&redirectTarget=cli`;

	callbacks.onAuth({ url });

	const { accessToken, refreshToken } = await pollForTokens(uuid, verifier, callbacks.signal);
	return {
		access: accessToken,
		refresh: refreshToken,
		expires: expiresFromAccess(accessToken),
	};
}

async function refreshCursorToken(
	credentials: OAuthCredentials,
	signal: AbortSignal,
): Promise<OAuthCredentials> {
	requireFire();

	const res = await fetch(`${apiBase()}/oauth/token`, {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify({
			grant_type: "refresh_token",
			refresh_token: credentials.refresh,
		}),
		signal,
	});

	if (!res.ok) {
		throw new Error("Cursor OAuth refresh failed");
	}

	const data = (await res.json()) as Record<string, unknown>;
	if (
		typeof data !== "object" ||
		data === null ||
		!("access_token" in data) ||
		(("shouldLogout" in data) && data.shouldLogout)
	) {
		throw new Error("Cursor OAuth refresh failed");
	}

	const access = String(data.access_token);
	return {
		access,
		refresh: credentials.refresh,
		expires: expiresFromAccess(access),
	};
}

export default function (pi: ExtensionAPI): void {
	pi.registerProvider("cursor", {
		name: "Cursor",
		baseUrl: "https://api2.cursor.sh",
		api: "cursor-api",
		models: [
			{
				id: "kimi-k3-max",
				name: "kimi-k3-max",
				reasoning: true,
				input: ["text"],
				cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
				contextWindow: 200000,
				maxTokens: 8192,
			},
		],
		oauth: {
			name: "Cursor",
			login: loginCursor,
			refreshToken: refreshCursorToken,
			getApiKey: (cred) => cred.access,
		},
		streamSimple: () => {
			throw new Error("E-cursor-stream deferred");
		},
	});
}
