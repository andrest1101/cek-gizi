import {
  assert,
  assertEquals,
  assertStringIncludes,
} from "https://deno.land/std@0.224.0/assert/mod.ts";
import type {
  AskGenerateInput,
  AskGenerateResult,
  AskNutritionDeps,
  AskQuotaResult,
} from "./index.ts";

// Jangan mulai server saat modul fungsi diimpor oleh test.
Deno.env.set("CEKGIZI_SKIP_SERVE", "1");
const mod = await import("./index.ts");
const { createAskNutritionHandler, detectRedFlag } = mod;
type Deps = AskNutritionDeps;
type GenerateResult = AskGenerateResult;

interface Calls {
  auth: number;
  quota: number;
  quotaUid: string;
  generate: number;
  lastGenerate: AskGenerateInput | null;
}

function makeDeps(
  opts: {
    quota?: AskQuotaResult;
    generate?: GenerateResult;
    configured?: boolean;
  } = {},
): { deps: Deps; calls: Calls } {
  const calls: Calls = {
    auth: 0,
    quota: 0,
    quotaUid: "",
    generate: 0,
    lastGenerate: null,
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
      calls.lastGenerate = input;
      return opts.generate ?? {
        kind: "ok",
        output: {
          answer: "Bubur hangat dengan telur dan wortel.",
          safety_flag: "none",
          followups: ["Boleh ditambah sayur hijau?"],
        },
      };
    },
  };
  return { deps, calls };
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
  return new Request("http://localhost/ask-nutrition", {
    method,
    headers,
    body: method === "POST" ? JSON.stringify(body) : undefined,
  });
}

function validBody(content = "Menu MPASI untuk bayi 12 bulan?"): unknown {
  return {
    messages: [{ role: "user", content }],
    context: { age_months: 12, sex: "female" },
  };
}

Deno.test("ask-nutrition: tanpa Bearer -> 401 authoritative", async () => {
  const { deps, calls } = makeDeps();
  const handler = createAskNutritionHandler(deps);
  const res = await handler(req(validBody(), { token: null }));
  assertEquals(res.status, 401);
  assertEquals((await res.json()).error, "unauthorized");
  assertEquals(calls.auth, 0);
});

Deno.test("ask-nutrition: JWT tidak valid -> 401", async () => {
  const { deps } = makeDeps();
  const res = await createAskNutritionHandler(deps)(
    req(validBody(), { token: "bad-token" }),
  );
  assertEquals(res.status, 401);
  assertEquals((await res.json()).error, "unauthorized");
});

Deno.test("ask-nutrition: metode selain POST -> 400", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAskNutritionHandler(deps)(
    req(validBody(), { method: "GET" }),
  );
  assertEquals(res.status, 400);
  assertEquals((await res.json()).error, "invalid_input");
  assertEquals(calls.generate, 0);
});

Deno.test("ask-nutrition: tidak terkonfigurasi -> 500 misconfigured", async () => {
  const { deps } = makeDeps({ configured: false });
  const res = await createAskNutritionHandler(deps)(req(validBody()));
  assertEquals(res.status, 500);
  assertEquals((await res.json()).error, "misconfigured");
});

Deno.test("ask-nutrition: input tidak valid -> 400, kuota/Gemini tidak jalan", async () => {
  const cases: Array<[string, unknown]> = [
    ["pesan terakhir bukan user", {
      messages: [{ role: "assistant", content: "halo" }],
      context: { age_months: 12, sex: "female" },
    }],
    ["pesan kosong", {
      messages: [],
      context: { age_months: 12, sex: "female" },
    }],
    ["usia di luar rentang", {
      messages: [{ role: "user", content: "halo" }],
      context: { age_months: 61, sex: "female" },
    }],
    ["jenis kelamin asing", {
      messages: [{ role: "user", content: "halo" }],
      context: { age_months: 12, sex: "unknown" },
    }],
    ["konten melebihi batas", {
      messages: [{ role: "user", content: "x".repeat(4001) }],
      context: { age_months: 12, sex: "female" },
    }],
  ];
  for (const [name, body] of cases) {
    const { deps, calls } = makeDeps();
    const res = await createAskNutritionHandler(deps)(req(body));
    assertEquals(res.status, 400, name);
    assertEquals((await res.json()).error, "invalid_input", name);
    assertEquals(calls.quota, 0, name);
    assertEquals(calls.generate, 0, name);
  }
});

Deno.test("ask-nutrition: red flag emergency tanpa kuota/Gemini", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAskNutritionHandler(deps)(
    req(validBody("Anak saya kejang tadi pagi, bagaimana?")),
  );
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.safety_flag, "emergency");
  assertStringIncludes(body.answer, "IGD");
  assertStringIncludes(body.answer, "112");
  assertEquals(body.followups, []);
  assertEquals(calls.quota, 0);
  assertEquals(calls.generate, 0);
});

Deno.test("ask-nutrition: red flag refer_doctor tanpa kuota/Gemini", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAskNutritionHandler(deps)(
    req(validBody("Bayi diare sejak pagi dan tidak mau minum")),
  );
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.safety_flag, "refer_doctor");
  assertStringIncludes(body.answer, "tenaga kesehatan");
  assertEquals(calls.quota, 0);
  assertEquals(calls.generate, 0);
});

Deno.test("ask-nutrition: kuota habis -> 429 sebelum Gemini", async () => {
  const { deps, calls } = makeDeps({ quota: "quota_daily" });
  const res = await createAskNutritionHandler(deps)(req(validBody()));
  assertEquals(res.status, 429);
  assertEquals((await res.json()).error, "quota_daily");
  assertEquals(calls.quotaUid, "user-1");
  assertEquals(calls.generate, 0);
});

Deno.test("ask-nutrition: kuota tidak tersedia -> 502", async () => {
  const { deps, calls } = makeDeps({ quota: "unavailable" });
  const res = await createAskNutritionHandler(deps)(req(validBody()));
  assertEquals(res.status, 502);
  assertEquals((await res.json()).error, "ai_unavailable");
  assertEquals(calls.generate, 0);
});

Deno.test("ask-nutrition: sukses meneruskan jawaban tervalidasi", async () => {
  const { deps, calls } = makeDeps();
  const res = await createAskNutritionHandler(deps)(req(validBody()));
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.answer, "Bubur hangat dengan telur dan wortel.");
  assertEquals(body.safety_flag, "none");
  assertEquals(body.followups, ["Boleh ditambah sayur hijau?"]);
  assertEquals(typeof body.request_id, "string");
  assertEquals(calls.quota, 1);
  assertEquals(calls.generate, 1);
});

Deno.test("ask-nutrition: konteks Gemini hanya usia dan jenis kelamin", async () => {
  const { deps, calls } = makeDeps();
  const body = {
    messages: [{ role: "user", content: "Menu apa hari ini?" }],
    context: {
      age_months: 18,
      sex: "male",
      name: "NamaRahasiaAnak",
      birth_date: "2025-01-01",
    },
  };
  const res = await createAskNutritionHandler(deps)(req(body));
  assertEquals(res.status, 200);
  const instruction = calls.lastGenerate?.systemInstruction ?? "";
  assertStringIncludes(instruction, "18 bulan");
  assertStringIncludes(instruction, "laki-laki");
  assert(!instruction.includes("NamaRahasiaAnak"));
  assert(!instruction.includes("2025-01-01"));
});

Deno.test("ask-nutrition: Gemini timeout -> 504, unavailable -> 502", async () => {
  const timeout = makeDeps({
    generate: { kind: "timeout", outcome: "timeout" },
  });
  const timeoutRes = await createAskNutritionHandler(timeout.deps)(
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
  const unavailableRes = await createAskNutritionHandler(unavailable.deps)(
    req(validBody()),
  );
  assertEquals(unavailableRes.status, 502);
  assertEquals((await unavailableRes.json()).error, "ai_unavailable");
});

Deno.test("ask-nutrition: output Gemini di luar skema ditolak -> 502", async () => {
  const badOutputs: Array<[string, unknown]> = [
    ["jawaban kosong", { answer: " ", safety_flag: "none", followups: [] }],
    ["flag asing", { answer: "x", safety_flag: "fatal", followups: [] }],
    ["followup berlebih", {
      answer: "x",
      safety_flag: "none",
      followups: ["a", "b", "c"],
    }],
    ["jawaban kepanjangan", {
      answer: "x".repeat(1501),
      safety_flag: "none",
      followups: [],
    }],
  ];
  for (const [name, output] of badOutputs) {
    const { deps } = makeDeps({ generate: { kind: "ok", output } });
    const res = await createAskNutritionHandler(deps)(req(validBody()));
    assertEquals(res.status, 502, name);
    assertEquals((await res.json()).error, "ai_unavailable", name);
  }
});

Deno.test("detectRedFlag: hanya pesan user, case-insensitive, emergency menang", () => {
  assertEquals(
    detectRedFlag([{ role: "assistant", content: "kejang" }]),
    "none",
  );
  assertEquals(
    detectRedFlag([{ role: "user", content: "Anak KEJANG" }]),
    "emergency",
  );
  assertEquals(
    detectRedFlag([{ role: "user", content: "bayi tidak mau minum" }]),
    "refer_doctor",
  );
  assertEquals(
    detectRedFlag([{ role: "user", content: "demam dan sesak" }]),
    "emergency",
  );
  assertEquals(
    detectRedFlag([{ role: "user", content: "menu MPASI apa hari ini?" }]),
    "none",
  );
});
