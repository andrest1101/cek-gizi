import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import type {
  AnalyzeMealDeps,
  ScanGenerateResult,
  ScanQuotaResult,
} from "./index.ts";

// Jangan mulai server saat modul fungsi diimpor oleh test.
Deno.env.set("CEKGIZI_SKIP_SERVE", "1");
const mod = await import("./index.ts");
const { createAnalyzeMealHandler, parseBase64 } = mod;
type Deps = AnalyzeMealDeps;
type GenerateResult = ScanGenerateResult;

interface Calls {
  auth: number;
  quota: number;
  quotaUid: string;
  generate: number;
  lastImageBase64: string | null;
}

function makeDeps(
  opts: {
    quota?: ScanQuotaResult;
    generate?: GenerateResult;
    configured?: boolean;
  } = {},
): { deps: Deps; calls: Calls } {
  const calls: Calls = {
    auth: 0,
    quota: 0,
    quotaUid: "",
    generate: 0,
    lastImageBase64: null,
  };
  const deps: Deps = {
    configured: opts.configured ?? true,
    authenticate: async (jwt) => {
      calls.auth++;
      return jwt === "good-token" ? "user-1" : null;
    },
    consumeQuota: async (uid) => {
      calls.quota++;
      calls.quotaUid = uid;
      return opts.quota ?? "ok";
    },
    generate: async (input) => {
      calls.generate++;
      calls.lastImageBase64 = input.imageBase64;
      return opts.generate ?? {
        kind: "ok",
        output: {
          is_food: true,
          image_quality: "ok",
          items: [
            { name: "Nasi", groups: ["grains_tubers"], confidence: 0.9 },
          ],
        },
      };
    },
  };
  return { deps, calls };
}

function b64OfBytes(size: number): string {
  const bytes = new Uint8Array(size).fill(7);
  let binary = "";
  const chunk = 8192;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}

function validBody(overrides: Record<string, unknown> = {}): unknown {
  return {
    image_base64: b64OfBytes(2048),
    mime_type: "image/jpeg",
    age_months: 12,
    ...overrides,
  };
}

function req(
  body: unknown,
  opts: { token?: string | null; method?: string } = {},
): Request {
  const method = opts.method ?? "POST";
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
  };
  if (opts.token !== null) {
    headers.Authorization = `Bearer ${opts.token ?? "good-token"}`;
  }
  return new Request("http://localhost/analyze-meal", {
    method,
    headers,
    body: method === "POST" ? JSON.stringify(body) : undefined,
  });
}

Deno.test("analyze-meal: tanpa Bearer -> 401", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAnalyzeMealHandler(deps)(
    req(validBody(), { token: null }),
  );
  assertEquals(res.status, 401);
  assertEquals((await res.json()).error, "unauthorized");
  assertEquals(calls.auth, 0);
});

Deno.test("analyze-meal: JWT tidak valid -> 401", async () => {
  const { deps } = makeDeps();
  const res = await createAnalyzeMealHandler(deps)(
    req(validBody(), { token: "bad-token" }),
  );
  assertEquals(res.status, 401);
  assertEquals((await res.json()).error, "unauthorized");
});

Deno.test("analyze-meal: metode selain POST -> 400 invalid_image", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAnalyzeMealHandler(deps)(
    req(validBody(), { method: "GET" }),
  );
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, "invalid_image");
  assertEquals(calls.quota, 0);
  assertEquals(calls.generate, 0);
});

Deno.test("analyze-meal: tidak terkonfigurasi -> 500 misconfigured", async () => {
  const { deps } = makeDeps({ configured: false });
  const res = await createAnalyzeMealHandler(deps)(req(validBody()));
  assertEquals(res.status, 500);
  assertEquals((await res.json()).error, "misconfigured");
});

Deno.test("analyze-meal: input tidak valid -> 400 sebelum kuota/Gemini", async () => {
  const cases: Array<[string, unknown]> = [
    ["mime bukan jpeg", validBody({ mime_type: "image/png" })],
    ["usia di luar rentang", validBody({ age_months: 61 })],
    ["base64 terlalu kecil", validBody({ image_base64: b64OfBytes(100) })],
    ["base64 rusak", validBody({ image_base64: "!!!bukan-base64!!!" })],
    ["base64 kosong", validBody({ image_base64: "" })],
  ];
  for (const [name, body] of cases) {
    const { deps, calls } = makeDeps();
    const res = await createAnalyzeMealHandler(deps)(req(body));
    assertEquals(res.status, 400, name);
    assertEquals((await res.json()).error, "invalid_image", name);
    assertEquals(calls.quota, 0, name);
    assertEquals(calls.generate, 0, name);
  }
});

Deno.test("analyze-meal: gambar > 1,5 MB -> 413", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAnalyzeMealHandler(deps)(
    req(validBody({ image_base64: b64OfBytes(1_500_001) })),
  );
  assertEquals(res.status, 413);
  assertEquals((await res.json()).error, "image_too_large");
  assertEquals(calls.quota, 0);
  assertEquals(calls.generate, 0);
});

Deno.test("analyze-meal: kuota habis -> 429 sebelum Gemini", async () => {
  const { deps, calls } = makeDeps({ quota: "quota_daily" });
  const res = await createAnalyzeMealHandler(deps)(req(validBody()));
  assertEquals(res.status, 429);
  assertEquals((await res.json()).error, "quota_daily");
  assertEquals(calls.quotaUid, "user-1");
  assertEquals(calls.generate, 0);
});

Deno.test("analyze-meal: kuota tidak tersedia -> 502", async () => {
  const { deps, calls } = makeDeps({ quota: "unavailable" });
  const res = await createAnalyzeMealHandler(deps)(req(validBody()));
  assertEquals(res.status, 502);
  assertEquals((await res.json()).error, "ai_unavailable");
  assertEquals(calls.generate, 0);
});

Deno.test("analyze-meal: sukses meneruskan hasil tervalidasi", async () => {
  const { deps, calls } = makeDeps();
  const image = b64OfBytes(2048);
  const res = await createAnalyzeMealHandler(deps)(
    req(validBody({ image_base64: image })),
  );
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.is_food, true);
  assertEquals(body.image_quality, "ok");
  assertEquals(body.items, [
    { name: "Nasi", groups: ["grains_tubers"], confidence: 0.9 },
  ]);
  assertEquals(body.notes, null);
  assertEquals(typeof body.request_id, "string");
  assertEquals(calls.quota, 1);
  assertEquals(calls.generate, 1);
  assertEquals(calls.lastImageBase64, image);
});

Deno.test("analyze-meal: Gemini timeout -> 504, unavailable -> 502", async () => {
  const timeout = makeDeps({
    generate: { kind: "timeout", outcome: "timeout" },
  });
  const timeoutRes = await createAnalyzeMealHandler(timeout.deps)(
    req(validBody()),
  );
  assertEquals(timeoutRes.status, 504);
  assertEquals((await timeoutRes.json()).error, "timeout");

  const unavailable = makeDeps({
    generate: {
      kind: "unavailable",
      outcome: "gemini_http_error",
      status: 503,
    },
  });
  const unavailableRes = await createAnalyzeMealHandler(unavailable.deps)(
    req(validBody()),
  );
  assertEquals(unavailableRes.status, 502);
  assertEquals((await unavailableRes.json()).error, "ai_unavailable");
});

Deno.test("analyze-meal: output Gemini di luar skema ditolak -> 502", async () => {
  const item = { name: "Nasi", groups: ["grains_tubers"], confidence: 0.9 };
  const badOutputs: Array<[string, unknown]> = [
    ["kelompok asing", {
      is_food: true,
      image_quality: "ok",
      items: [{ ...item, groups: ["tidak_ada"] }],
    }],
    ["confidence di luar rentang", {
      is_food: true,
      image_quality: "ok",
      items: [{ ...item, confidence: 1.5 }],
    }],
    ["item lebih dari 12", {
      is_food: true,
      image_quality: "ok",
      items: Array.from({ length: 13 }, () => item),
    }],
    ["groups kosong", {
      is_food: true,
      image_quality: "ok",
      items: [{ ...item, groups: [] }],
    }],
    ["is_food bukan boolean", {
      is_food: "yes",
      image_quality: "ok",
      items: [],
    }],
  ];
  for (const [name, output] of badOutputs) {
    const { deps } = makeDeps({ generate: { kind: "ok", output } });
    const res = await createAnalyzeMealHandler(deps)(req(validBody()));
    assertEquals(res.status, 502, name);
    assertEquals((await res.json()).error, "ai_unavailable", name);
  }
});

Deno.test("parseBase64: valid, rusak, dan kosong", () => {
  const valid = parseBase64(btoa("halo"));
  assertEquals(valid?.length, 4);
  assertEquals(parseBase64("!!!"), null);
  assertEquals(parseBase64("")?.length, 0);
});
