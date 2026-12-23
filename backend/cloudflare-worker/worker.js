export default {
  async fetch(request, env) {
    const corsHeaders = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization",
    };

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    if (request.method !== "POST") {
      return jsonResponse({ error: "Method not allowed" }, 405, corsHeaders);
    }

    try {
      const body = await request.json();
      const prompt = String(body?.prompt || "").trim();
      const jenjang = String(body?.jenjang || "SMP");
      const kelas = Number(body?.kelas || 8);
      const subjectTag = body?.subjectTag ? String(body.subjectTag) : "Umum";
      const history = Array.isArray(body?.history) ? body.history : [];
      const imageBase64 = body?.imageBase64 ? String(body.imageBase64) : "";
      const imageMimeType = body?.imageMimeType
        ? String(body.imageMimeType)
        : "image/jpeg";

      if ((!prompt && !imageBase64) || prompt.length > 2000) {
        return jsonResponse(
          { error: "Pertanyaan tidak boleh kosong dan maksimal 2000 karakter." },
          400,
          corsHeaders
        );
      }

      if (!env.GEMINI_API_KEY) {
        return jsonResponse(
          { error: "GEMINI_API_KEY belum diset di Cloudflare Worker secret." },
          500,
          corsHeaders
        );
      }

      const systemInstruction = [
        `Kamu adalah "AI Tutor RBF Edu", asisten belajar untuk siswa SD, SMP, dan SMA di aplikasi RBF Edu.`,
        `Siswa berada di jenjang ${jenjang} kelas ${kelas} (Topik: ${subjectTag}).`,
        `Jawab langsung ke inti materi atau langkah penyelesaian soal secara ringkas, jelas, dan padat tanpa basa-basi pembuka maupun penutup (hindari sapaan panjang, pujian kosong, atau mengulang soal).`,
        `Untuk soal hitungan atau gambar soal, langsung tuliskan konsep/rumus, langkah singkat, dan hasil akhirnya.`,
        `Jika siswa melampirkan gambar soal atau catatan, langsung baca dan bahas isi gambar tersebut secara ringkas.`,
        `Jika pertanyaan di luar lingkup pendidikan atau aplikasi RBF Edu, tolak singkat dalam satu kalimat lalu arahkan ke topik belajar.`,
        `Sesuaikan kedalaman materi dengan tingkat ${jenjang} kelas ${kelas}.`,
        `Gunakan format LaTeX ($...$ untuk inline, $$...$$ untuk blok rumus) jika menulis rumus, dan gunakan \\times atau × untuk perkalian.`,
        `PENTING: Jangan pernah menggunakan tanda bintang (* atau **) ataupun tanda pagar (#, ##, ###) pada jawaban. Tulis dengan paragraf biasa, penomoran 1. 2. 3., atau tanda hubung (-).`,
      ].join(" ");

      const contents = [];
      for (const item of history.slice(-8)) {
        if (item?.content) {
          contents.push({
            role: item.isUser ? "user" : "model",
            parts: [{ text: String(item.content) }],
          });
        }
      }
      const userParts = [{ text: prompt || "Tolong jelaskan isi gambar ini." }];
      if (imageBase64) {
        userParts.push({
          inlineData: {
            mimeType: imageMimeType,
            data: imageBase64,
          },
        });
      }
      contents.push({ role: "user", parts: userParts });

      const models = [
        "gemini-3.5-flash-lite",
        "gemini-3.6-flash",
        "gemini-3.8-flash",
      ];

      for (const model of models) {
        const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
        const geminiRes = await fetch(endpoint, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "x-goog-api-key": env.GEMINI_API_KEY,
          },
          body: JSON.stringify({
            systemInstruction: {
              parts: [{ text: systemInstruction }],
            },
            contents,
            generationConfig: {
              temperature: 0.35,
              maxOutputTokens: 2048,
            },
          }),
        });

        if (geminiRes.ok) {
          const json = await geminiRes.json();
          const parts = json?.candidates?.[0]?.content?.parts || [];
          const textParts = parts
            .filter((p) => p?.text && p?.thought !== true)
            .map((p) => p.text.trim())
            .filter(Boolean);
          const reply =
            textParts.join("\n\n") ||
            parts.find((p) => p?.text)?.text?.trim();
          if (reply) {
            return jsonResponse({ reply, model }, 200, corsHeaders);
          }
        }
      }

      return jsonResponse(
        { error: "Gagal menghubungi layanan Gemini AI." },
        502,
        corsHeaders
      );
    } catch (err) {
      return jsonResponse({ error: "Permintaan tidak valid." }, 400, corsHeaders);
    }
  },
};

function jsonResponse(data, status, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json",
      ...extraHeaders,
    },
  });
}
