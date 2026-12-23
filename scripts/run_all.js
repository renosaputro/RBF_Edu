const fs = require("fs");
const http = require("http");
const path = require("path");
const { spawn, execFileSync, execSync } = require("child_process");

const ROOT_DIR = path.resolve(__dirname, "..");
const API_DIR = path.join(ROOT_DIR, "backend", "mysql-api");
const DEFAULT_AI_ENDPOINT =
  process.env.AI_TUTOR_ENDPOINT ||
  "https://belajarku-ai-tutor.belajarku.workers.dev";

function readApiPort() {
  const envPath = path.join(API_DIR, ".env");
  if (fs.existsSync(envPath)) {
    const raw = fs.readFileSync(envPath, "utf8");
    const match = raw.match(/^\s*PORT\s*=\s*(\d+)\s*$/m);
    if (match) return Number(match[1]);
  }
  return Number(process.env.PORT || 3000);
}

function readGeminiApiKey() {
  if (process.env.GEMINI_API_KEY) return process.env.GEMINI_API_KEY.trim();
  const candidates = [path.join(ROOT_DIR, ".env"), path.join(API_DIR, ".env")];
  for (const envPath of candidates) {
    if (!fs.existsSync(envPath)) continue;
    const raw = fs.readFileSync(envPath, "utf8");
    const match = raw.match(/^\s*GEMINI_API_KEY\s*=\s*(.+?)\s*$/m);
    if (match) return match[1].replace(/^["']|["']$/g, "").trim();
  }
  return "";
}

function resolveFlutterBin() {
  if (process.platform === "win32") {
    const candidates = [
      process.env.FLUTTER_BIN,
      "C:\\src\\flutter\\bin\\flutter.bat",
      "C:\\flutter\\bin\\flutter.bat",
    ].filter(Boolean);
    for (const c of candidates) {
      if (fs.existsSync(c)) return c;
    }
  }
  return "flutter";
}

function resolveAdbBin() {
  if (process.platform === "win32") {
    const sdkRoot =
      process.env.ANDROID_HOME ||
      process.env.ANDROID_SDK_ROOT ||
      path.join(process.env.LOCALAPPDATA || "", "Android", "Sdk");
    const candidate = path.join(sdkRoot, "platform-tools", "adb.exe");
    if (fs.existsSync(candidate)) return candidate;
  }
  return "adb";
}

function spawnFlutter(flutterBin, args, options) {
  if (process.platform === "win32") {
    const quoted = [flutterBin, ...args]
      .map((a) => (/[ \t"&|<>^=]/.test(a) ? `"${a.replace(/"/g, '\\"')}"` : a))
      .join(" ");
    return spawn("cmd.exe", ["/d", "/s", "/c", `"${quoted}"`], {
      ...options,
      windowsVerbatimArguments: true,
    });
  }
  return spawn(flutterBin, args, options);
}

function checkHealth(port) {
  return new Promise((resolve) => {
    const req = http.get(
      `http://127.0.0.1:${port}/api/health`,
      { timeout: 1500 },
      (res) => {
        let body = "";
        res.on("data", (chunk) => (body += chunk));
        res.on("end", () => {
          resolve({ reachable: true, ok: res.statusCode === 200, body });
        });
      }
    );
    req.on("error", () => resolve({ reachable: false, ok: false }));
    req.on("timeout", () => {
      req.destroy();
      resolve({ reachable: false, ok: false });
    });
  });
}

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}

async function ensureMysqlApi(port) {
  const existing = await checkHealth(port);
  if (existing.reachable) {
    if (existing.ok) {
      console.log(`[MySQL-API] Sudah aktif dan terhubung di port ${port}.`);
    } else {
      console.log(
        `[MySQL-API] Server aktif di port ${port}, tetapi service MySQL database belum hidup (aplikasi tetap jalan memakai mode lokal + AI Tutor).`
      );
    }
    return null;
  }

  const serverScript = path.join(API_DIR, "server.js");
  if (!fs.existsSync(serverScript)) {
    console.log("[MySQL-API] File server.js tidak ditemukan, melewati.");
    return null;
  }

  console.log(`[MySQL-API] Menjalankan server Node di port ${port}...`);
  const child = spawn(process.execPath, [serverScript], {
    cwd: API_DIR,
    stdio: ["ignore", "pipe", "pipe"],
  });

  child.stdout.on("data", (d) => {
    const msg = d.toString().trim();
    if (msg) console.log(`[MySQL-API] ${msg}`);
  });
  child.stderr.on("data", (d) => {
    const msg = d.toString().trim();
    if (msg) console.error(`[MySQL-API] ${msg}`);
  });

  for (let i = 0; i < 15; i++) {
    await sleep(300);
    const status = await checkHealth(port);
    if (status.reachable) {
      if (status.ok) {
        console.log(`[MySQL-API] Siap dan terhubung ke database MySQL.`);
      } else {
        console.log(
          `[MySQL-API] API berjalan di port ${port}, namun database MySQL lokal (port 3306) belum menyala. Nyalakan XAMPP/MySQL jika ingin sinkron ke MySQL.`
        );
      }
      return child;
    }
  }

  console.log(
    "[MySQL-API] Server masih memulai atau port sibuk; Flutter tetap dijalankan."
  );
  return child;
}

function listFlutterDevices(flutterBin) {
  try {
    const cmd =
      process.platform === "win32"
        ? `"${flutterBin}" devices --machine`
        : `${flutterBin} devices --machine`;
    const out = execSync(cmd, {
      cwd: ROOT_DIR,
      encoding: "utf8",
      stdio: ["ignore", "pipe", "pipe"],
    });
    const parsed = JSON.parse(out);
    return Array.isArray(parsed) ? parsed : [];
  } catch (err) {
    console.error("[Device] Gagal membaca daftar device:", err.message);
    return [];
  }
}

function pickTargetDevice(devices, mode, explicitId) {
  if (explicitId) {
    const matched = devices.find(
      (d) => d.id.toLowerCase() === explicitId.toLowerCase()
    );
    return matched || { id: explicitId, name: explicitId, targetPlatform: "android", emulator: explicitId.startsWith("emulator-") };
  }

  const androidPhysical = devices.filter(
    (d) =>
      String(d.targetPlatform || "").startsWith("android") && d.emulator !== true
  );
  const androidEmulators = devices.filter(
    (d) =>
      String(d.targetPlatform || "").startsWith("android") && d.emulator === true
  );

  if (mode === "usb") {
    return androidPhysical[0] || null;
  }
  if (mode === "emu") {
    return androidEmulators[0] || null;
  }

  return androidPhysical[0] || androidEmulators[0] || devices[0] || null;
}

function setupAdbReverse(adbBin, deviceId, port) {
  try {
    execFileSync(adbBin, ["-s", deviceId, "reverse", `tcp:${port}`, `tcp:${port}`], {
      stdio: "inherit",
    });
    console.log(`[ADB] Port forwarding USB siap: tcp:${port} -> HP (${deviceId}).`);
    return true;
  } catch (err) {
    console.warn(
      `[ADB] Gagal menjalankan adb reverse pada ${deviceId}. Pastikan USB Debugging aktif.`
    );
    return false;
  }
}

function parseArgs(argv) {
  let mode = "auto";
  let checkOnly = false;
  let explicitId = null;

  for (const arg of argv) {
    if (arg.startsWith("--mode=")) {
      mode = arg.slice(7);
    } else if (arg === "--check") {
      checkOnly = true;
    } else if (!arg.startsWith("-")) {
      explicitId = arg;
    }
  }
  return { mode, checkOnly, explicitId };
}

async function main() {
  const { mode, checkOnly, explicitId } = parseArgs(process.argv.slice(2));
  const port = readApiPort();
  const flutterBin = resolveFlutterBin();
  const adbBin = resolveAdbBin();

  if (checkOnly) {
    const devices = listFlutterDevices(flutterBin);
    const target = pickTargetDevice(devices, mode, explicitId);
    console.log(
      JSON.stringify(
        {
          mode,
          port,
          flutterBin,
          adbBin,
          aiTutorEndpoint: DEFAULT_AI_ENDPOINT,
          detectedDevices: devices.map((d) => ({
            id: d.id,
            name: d.name,
            targetPlatform: d.targetPlatform,
            emulator: d.emulator,
          })),
          selectedTarget: target
            ? { id: target.id, name: target.name, emulator: target.emulator }
            : null,
        },
        null,
        2
      )
    );
    return;
  }

  if (mode === "apk") {
    console.log("[Build] Membuat APK debug dengan endpoint AI Tutor...");
    const buildArgs = [
      "build",
      "apk",
      "--debug",
      `--dart-define=AI_TUTOR_ENDPOINT=${DEFAULT_AI_ENDPOINT}`,
    ];
    const buildProc = spawnFlutter(flutterBin, buildArgs, {
      cwd: ROOT_DIR,
      stdio: "inherit",
    });
    buildProc.on("exit", (code) => process.exit(code ?? 0));
    return;
  }

  const devices = listFlutterDevices(flutterBin);
  const target = pickTargetDevice(devices, mode, explicitId);

  if (!target) {
    if (mode === "usb") {
      console.error(
        "[Error] Tidak ada HP Android via USB yang terdeteksi. Hubungkan kabel USB dan aktifkan USB Debugging lalu jalankan `npm run usb` lagi."
      );
    } else if (mode === "emu") {
      console.error(
        "[Error] Tidak ada emulator Android yang sedang menyala. Buka Android Emulator terlebih dahulu lalu jalankan `npm run emu`."
      );
    } else {
      console.error(
        "[Error] Tidak ada perangkat/emulator yang terdeteksi oleh `flutter devices`. Colokkan HP via USB atau buka Android Emulator terlebih dahulu."
      );
    }
    process.exit(1);
  }

  const apiChild = await ensureMysqlApi(port);

  const isAndroid = String(target.targetPlatform || "").startsWith("android");
  const isEmulator = target.emulator === true;
  let mysqlApiUrl = `http://127.0.0.1:${port}`;

  if (isAndroid && isEmulator) {
    mysqlApiUrl = `http://10.0.2.2:${port}`;
  } else if (isAndroid && !isEmulator) {
    setupAdbReverse(adbBin, target.id, port);
    mysqlApiUrl = `http://127.0.0.1:${port}`;
  }

  console.log("========================================");
  console.log(`Target Device : ${target.name} (${target.id})`);
  console.log(`MySQL API URL : ${mysqlApiUrl}`);
  console.log(`AI Endpoint   : ${DEFAULT_AI_ENDPOINT}`);
  console.log("========================================");

  const geminiApiKey = readGeminiApiKey();
  const flutterArgs = [
    "run",
    "-d",
    target.id,
    `--dart-define=AI_TUTOR_ENDPOINT=${DEFAULT_AI_ENDPOINT}`,
    `--dart-define=MYSQL_API_URL=${mysqlApiUrl}`,
    ...(geminiApiKey ? [`--dart-define=GEMINI_API_KEY=${geminiApiKey}`] : []),
  ];

  const flutterProc = spawnFlutter(flutterBin, flutterArgs, {
    cwd: ROOT_DIR,
    stdio: "inherit",
  });

  const cleanup = () => {
    if (apiChild && !apiChild.killed) {
      apiChild.kill();
    }
  };

  process.on("SIGINT", () => {
    cleanup();
    process.exit(0);
  });
  process.on("SIGTERM", () => {
    cleanup();
    process.exit(0);
  });

  flutterProc.on("exit", (code) => {
    cleanup();
    process.exit(code ?? 0);
  });
}

main().catch((err) => {
  console.error("[Launcher Error]", err);
  process.exit(1);
});
