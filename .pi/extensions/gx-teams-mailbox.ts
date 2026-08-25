/**
 * gx-teams mailbox — PATH wrapper around `gx-teams` (livepatch 0006 analog).
 * JSONL is a log, not live DM, not proof of delivery.
 * xbgst-mailbox is not on PATH; last-line reads the inbox file.
 * Host ceiling: 64 in-flight gx-teams calls. gx-* names only.
 */

import { existsSync, lstatSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { StringEnum, Type } from "@earendil-works/pi-ai";
import type { ExecResult, ExtensionAPI } from "@earendil-works/pi-coding-agent";

const MAX_CONCURRENT = 64;
const NAME_RE = /^gx-[A-Za-z0-9][A-Za-z0-9_-]{0,58}$/;
const DENY_EXACT = new Set([
	"xask",
	"general-purpose",
	"general_purpose",
	"generalpurpose",
	"explore",
	"claude",
	"teamcreate",
]);
const LOG_DISCLAIMER = "JSONL is a log, not live DM, not proof of delivery";

let inFlight = 0;

function teamsBin(): string {
	const v = process.env.GX_TEAMS_BIN?.trim();
	return v ? v : "gx-teams";
}

function stateRoot(): string {
	const v = process.env.GX_TEAMS_STATE?.trim();
	return v ? v : join(homedir(), ".gx-teams");
}

function refuseOperatorTeam(team: string): void {
	if (team === "0" || team === "1") {
		throw new Error(`denied team: ${team}`);
	}
}

function resolveTeam(team: string | undefined, fallback: "required" | "xbgst"): string {
	const fromArg = team?.trim();
	if (fromArg) {
		refuseOperatorTeam(fromArg);
		return fromArg;
	}
	const fromEnv = process.env.GX_TEAM?.trim();
	if (fromEnv) {
		refuseOperatorTeam(fromEnv);
		return fromEnv;
	}
	if (fallback === "xbgst") {
		refuseOperatorTeam("xbgst");
		return "xbgst";
	}
	throw new Error("team required");
}

function deniedName(name: string): string | undefined {
	const lower = name.trim().toLowerCase();
	if (DENY_EXACT.has(lower)) return lower;
	const rest = lower.startsWith("gx-") ? lower.slice(3) : lower;
	if (DENY_EXACT.has(rest)) return rest;
	if (/^general[-_]?purpose$/.test(rest) || rest === "explore") return rest;
	return undefined;
}

function assertSpawnName(name: string): string {
	const trimmed = name.trim();
	if (!trimmed) throw new Error("name is required");
	const denied = deniedName(trimmed);
	if (denied) {
		throw new Error(
			`banned spawn name "${trimmed}": gx-* only, general-purpose/explore hard-banned (${denied})`,
		);
	}
	if (!NAME_RE.test(trimmed)) {
		throw new Error(`name must match ${NAME_RE}: "${trimmed}"`);
	}
	return trimmed;
}

function inboxDir(team: string): string {
	return join(stateRoot(), team, "inboxes");
}

function inboxPath(team: string, to: string): string {
	return join(inboxDir(team), `${to}.jsonl`);
}

function assertNotSymlink(path: string): void {
	if (existsSync(path) && lstatSync(path).isSymbolicLink()) {
		throw new Error(`refusing symlink inbox: ${path}`);
	}
}

function requireInboxes(team: string): string {
	const dir = inboxDir(team);
	if (!existsSync(dir) || !lstatSync(dir).isDirectory()) {
		throw new Error(`missing inboxes dir for team ${team}`);
	}
	assertNotSymlink(dir);
	return dir;
}

function lastJsonlLine(team: string, to: string): { raw: string; record: unknown } {
	requireInboxes(team);
	const path = inboxPath(team, to);
	assertNotSymlink(path);
	if (!existsSync(path)) {
		throw new Error(`empty JSONL log: ${path}`);
	}
	const lines = readFileSync(path, "utf8")
		.split(/\r?\n/)
		.map((l) => l.trim())
		.filter(Boolean);
	if (lines.length === 0) {
		throw new Error(`empty JSONL log: ${path}`);
	}
	const raw = lines[lines.length - 1];
	let record: unknown = raw;
	try {
		record = JSON.parse(raw);
	} catch {
		// log line may be non-JSON; still a log line
	}
	return { raw, record };
}

async function runGxTeams(
	pi: ExtensionAPI,
	args: string[],
	signal: AbortSignal | undefined,
	opts: { unsetGxL1: boolean; timeout: number },
): Promise<ExecResult> {
	if (inFlight >= MAX_CONCURRENT) {
		throw new Error(`gx-teams cap reached: ${MAX_CONCURRENT} calls in flight`);
	}
	inFlight++;
	try {
		const envArgs = [
			"XBGST_MAILBOX_ALLOW_JQ=1",
			...(opts.unsetGxL1 ? (["-u", "GX_L1"] as const) : []),
			teamsBin(),
			...args,
		];
		const result = await pi.exec("env", envArgs, { signal, timeout: opts.timeout });
		if (result.killed) {
			throw new Error("gx-teams cancelled");
		}
		const combined = `${result.stdout}${result.stderr}`;
		if (combined.toLowerCase().includes("hardcap")) {
			throw new Error(result.stderr.trim() || result.stdout.trim() || combined.trim());
		}
		if (result.code !== 0) {
			throw new Error(
				`gx-teams ${args[0] ?? "exec"} exited ${result.code}: ${result.stderr.trim() || result.stdout.trim()}`,
			);
		}
		return result;
	} finally {
		inFlight--;
	}
}

export default function (pi: ExtensionAPI) {
	pi.registerTool({
		name: "gx_dm",
		label: "gx-teams DM",
		description:
			"Send a gx-teams direct message (appends JSONL inbox log) or read the last JSONL log line. " +
			"JSONL is a log, not live DM, not proof of delivery. A stdout `sent` means the log line was appended.",
		promptSnippet: "Send or read a gx-teams JSONL mailbox line (not proof of delivery)",
		promptGuidelines: [
			"Use gx_dm to append a gx-teams inbox JSONL line or read the last log line; JSONL is a log, not live DM, not proof of delivery.",
			"Never use gx_dm against frozen operator teams 0 or 1.",
		],
		parameters: Type.Object({
			to: Type.String({ description: "Recipient teammate inbox / pane name" }),
			text: Type.String({ description: "Message body; ignored when op=last" }),
			team: Type.Optional(Type.String({ description: "Team id. Default $GX_TEAM; error if unset." })),
			op: Type.Optional(
				StringEnum(["send", "last"] as const, {
					description: "send (default) writes gx-teams dm; last reads the inbox JSONL log",
				}),
			),
		}),
		async execute(_id, params, signal) {
			const to = params.to.trim();
			if (!to) throw new Error("to is required");
			const team = resolveTeam(params.team, "required");
			const op = params.op ?? "send";

			if (op === "last") {
				const { raw, record } = lastJsonlLine(team, to);
				return {
					content: [
						{
							type: "text",
							text: `last JSONL object for ${to} on team ${team} (${LOG_DISCLAIMER}): ${raw}`,
						},
					],
					details: { op, team, to, live: "skipped", record, success: true },
				};
			}

			const text = params.text;
			if (!text) throw new Error("text is required");
			requireInboxes(team);

			const result = await runGxTeams(
				pi,
				["dm", "--team", team, "--to", to, "--text", text],
				signal,
				{ unsetGxL1: false, timeout: 20_000 },
			);
			if (!result.stdout.includes("sent")) {
				throw new Error(`gx-teams dm stdout missing sent: ${result.stdout.trim()}`);
			}

			let record: unknown = null;
			try {
				record = lastJsonlLine(team, to).record;
			} catch {
				record = null;
			}
			const recTxt = record === null ? "null" : JSON.stringify(record);
			return {
				content: [
					{
						type: "text",
						text: `logged to JSONL (${LOG_DISCLAIMER}). sent. live=skipped. record=${recTxt}`,
					},
				],
				details: {
					op: "send",
					team,
					to,
					live: "skipped",
					record,
					exitCode: result.code,
					success: true,
				},
			};
		},
	});

	pi.registerTool({
		name: "gx_spawn",
		label: "gx-teams Spawn",
		description:
			"Spawn a named gx-teams teammate via `gx-teams spawn -- cmd` (not a general-purpose/explore subagent). " +
			"gx-* names only. Host ceiling 64. If gx-teams prints hardcap, that error is final.",
		promptSnippet: "Spawn a named gx-* teammate via gx-teams (cap 64; never GP/explore)",
		promptGuidelines: [
			"Use gx_spawn only with gx-* names; never spawn general-purpose, explore, xask, claude, or teamcreate agents.",
			"Never use gx_spawn in wave sizes 4 or 5; host ceiling is 64.",
			"If gx_spawn reports hardcap, do not retry as a built-in subagent.",
		],
		parameters: Type.Object({
			name: Type.String({
				description: "Teammate pane name; must match ^gx-[A-Za-z0-9][A-Za-z0-9_-]{0,58}$",
			}),
			cmd: Type.Array(Type.String(), {
				minItems: 1,
				description: "Command argv passed after `-- cmd`",
			}),
			team: Type.Optional(
				Type.String({ description: "Team id. Default $GX_TEAM, else xbgst." }),
			),
			description: Type.Optional(Type.String({ description: "Optional 3-5 word label" })),
		}),
		async execute(_id, params, signal) {
			const name = assertSpawnName(params.name);
			const team = resolveTeam(params.team, "xbgst");
			const argv = params.cmd[0] === "cmd" ? params.cmd.slice(1) : params.cmd;
			if (argv.length === 0) throw new Error("cmd requires a command");
			const result = await runGxTeams(
				pi,
				["spawn", "--team", team, "--name", name, "--", "cmd", ...argv],
				signal,
				{ unsetGxL1: true, timeout: 60_000 },
			);
			const label = params.description?.trim() ?? "";
			const body = result.stdout.trim() || `spawned ${name}`;
			return {
				content: [{ type: "text", text: label ? `${label}: ${body}` : body }],
				details: { exitCode: result.code, team, name, success: true },
			};
		},
	});

	pi.registerTool({
		name: "gx_status",
		label: "gx-teams Status",
		description:
			"Read gx-teams team status (config.json). Status-only. Unknown ops error. Inbox last-line is gx_dm op=last.",
		promptSnippet: "Read gx-teams config.json status (no nuke)",
		promptGuidelines: [
			"Use gx_status only for gx-teams config.json status; nuke is CLI refuse, not gx_status.",
			"Use gx_dm with op=last to read an inbox JSONL log line, not gx_status.",
		],
		parameters: Type.Object({
			op: StringEnum(["status"] as const, { description: "status only. Unknown ops error." }),
			team: Type.Optional(Type.String({ description: "Team id. Default $GX_TEAM." })),
		}),
		async execute(_id, params) {
			if (params.op !== "status") {
				throw new Error(
					`unknown op: ${params.op} (gx_status is status-only; nuke is CLI refuse, not this tool)`,
				);
			}
			const team = resolveTeam(params.team, "required");
			const path = join(stateRoot(), team, "config.json");
			let body: string;
			try {
				body = readFileSync(path, "utf8");
			} catch (e) {
				throw new Error(`read ${path}: ${e instanceof Error ? e.message : String(e)}`);
			}
			return {
				content: [{ type: "text", text: body }],
				details: { op: "status", team, success: true },
			};
		},
	});
}
