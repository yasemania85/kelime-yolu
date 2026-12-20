import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function normalizeWord(value: string) {
  return value.trim().normalize("NFC").toLocaleUpperCase("tr-TR");
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ valid: false, error: "Method not allowed" }, 405);
  }

  try {
    const body = await request.json();
    const word = normalizeWord(typeof body.word === "string" ? body.word : "");
    if (!/^[A-ZÇĞİÖŞÜ]{3,}$/.test(word)) {
      return jsonResponse({ valid: false, is_new: false });
    }

    // Verify the candidate against the Turkish Language Association's
    // Current Turkish Dictionary before adding it to the shared pool.
    const tdkResponse = await fetch(
      `https://sozluk.gov.tr/gts?ara=${encodeURIComponent(word.toLocaleLowerCase("tr-TR"))}`,
      { headers: { "Accept": "application/json" } },
    );
    if (!tdkResponse.ok) {
      return jsonResponse({ valid: false, verification_unavailable: true }, 503);
    }

    const entries = await tdkResponse.json();
    const valid = Array.isArray(entries) && entries.some((entry) => {
      const headword = typeof entry?.madde === "string"
        ? normalizeWord(entry.madde)
        : "";
      return headword === word;
    });

    if (!valid) {
      return jsonResponse({ valid: false, is_new: false });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !serviceRoleKey) {
      return jsonResponse({ valid: false, error: "Server configuration error" }, 500);
    }

    const admin = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data, error } = await admin.rpc("register_bonus_word", {
      p_word: word,
    });
    if (error) {
      console.error("register_bonus_word failed:", error.message);
      return jsonResponse({ valid: false, error: "Could not save bonus word" }, 500);
    }

    return jsonResponse({ valid: true, is_new: data === true });
  } catch (error) {
    console.error("Bonus word validation failed:", error);
    return jsonResponse({ valid: false, error: "Validation failed" }, 500);
  }
});
