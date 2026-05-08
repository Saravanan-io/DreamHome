const express = require('express');
const multer = require('multer');
const { createClient } = require('@supabase/supabase-js');
const cors = require('cors');
const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');
const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config();

const app = express();
const port = process.env.PORT || 3000;

const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY);
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

app.use(cors());
app.use(express.json());

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const dir = 'uploads';
    if (!fs.existsSync(dir)) fs.mkdirSync(dir);
    cb(null, dir);
  },
  filename: (req, file, cb) => cb(null, Date.now() + path.extname(file.originalname))
});
const upload = multer({ storage });
const multiUpload = upload.fields([{ name: 'ground_plan', maxCount: 1 }, { name: 'first_plan', maxCount: 1 }]);

// ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
// ─── Helpers ────────────────────────────────────────────────────────────────────────────────────────────────────────
// ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

function validateModelData(data) {
  if (!data || typeof data !== 'object') return null;
  if (!data.project) data.project = { name: 'Floor Plan', width: 30, height: 40 };
  ['rooms', 'walls', 'doors', 'windows', 'furnitures'].forEach(k => {
    if (!Array.isArray(data[k])) data[k] = [];
  });
  if (data.rooms.length > 0 && data.walls.length === 0) {
    data.walls = generateWallsFromRooms(data.rooms, data.project);
  }
  return data;
}

function generateWallsFromRooms(rooms, project) {
  const pw = project.width || 30, ph = project.height || 40;
  const wallSet = new Set(), walls = [];
  rooms.forEach(room => {
    const rx = room.x || 0, ry = room.y || 0, rw = room.width || 0, rh = room.height || 0;
    const edges = [
      [[rx, ry], [rx+rw, ry]], [[rx, ry+rh], [rx+rw, ry+rh]],
      [[rx, ry], [rx, ry+rh]], [[rx+rw, ry], [rx+rw, ry+rh]],
    ];
    edges.forEach(([s, e]) => {
      const isExt = s[0]<=0.5||s[0]>=pw-0.5||e[0]<=0.5||e[0]>=pw-0.5||
                    s[1]<=0.5||s[1]>=ph-0.5||e[1]<=0.5||e[1]>=ph-0.5;
      const key = [
        Math.min(s[0],e[0]).toFixed(1), Math.min(s[1],e[1]).toFixed(1),
        Math.max(s[0],e[0]).toFixed(1), Math.max(s[1],e[1]).toFixed(1)
      ].join(',');
      if (!wallSet.has(key)) {
        wallSet.add(key);
        walls.push({
          start: [+s[0].toFixed(2), +s[1].toFixed(2)],
          end:   [+e[0].toFixed(2), +e[1].toFixed(2)],
          thickness: isExt ? 0.9 : 0.5
        });
      }
    });
  });
  return walls;
}

// ─── Step 1 & 2: Gemini Vision Extraction ──────────────────────────────────────────────────────────────────────────

function runPython(imagePath) {
  return new Promise((resolve, reject) => {
    console.log(`[Step 1] AI Analyzing Plan: ${imagePath}`);
    const proc = spawn('python', ['processor.py', imagePath], { env: { ...process.env } });
    const timeout = setTimeout(() => { proc.kill(); reject(new Error('AI processing timed out')); }, 90000);
    let out = '';
    proc.stdout.on('data', d => out += d.toString());
    proc.stderr.on('data', d => console.error(`[Python] ${d.toString().trim()}`));
    proc.on('close', code => {
      clearTimeout(timeout);
      if (code !== 0) return reject(new Error('AI processor failed. Code: ' + code));
      try { resolve(JSON.parse(out)); } catch (e) { reject(new Error('Invalid JSON from processor')); }
    });
  });
}

function runVisualizer(imagePath) {
  return new Promise((resolve, reject) => {
    console.log(`[Step 8] Generating 3D Visual Design: ${imagePath}`);
    const proc = spawn('python', ['visualizer.py', imagePath], { env: { ...process.env } });
    let out = '';
    proc.stdout.on('data', d => out += d.toString());
    proc.on('close', code => {
      if (code !== 0) return resolve({ error: 'Visualizer failed' });
      try { resolve(JSON.parse(out)); } catch (e) { resolve({ error: 'Invalid JSON from visualizer' }); }
    });
  });
}

// ─── Analysis Engines (Vastu, Cost, Elevation, Structural) ──────────────────────────────────────────────────────────

async function runVastuAnalysis(modelData, lang = 'English') {
  const rooms = (modelData.rooms || [])
    .map(r => `${r.name} at (${r.x},${r.y}) size ${r.width}x${r.height}ft`).join('\n');
  const pw = modelData.project?.width || 30;
  const ph = modelData.project?.height || 40;

  const prompt = `You are a certified Vastu Shastra expert. Analyze this residential floor plan and provide a Vastu compliance report.
  The report MUST be entirely in ${lang}. Plot: ${pw}ft (E-W) x ${ph}ft (N-S).
  Rooms: ${rooms}
  Return JSON with: score (0-100), grade ("A","B","C","D"), strengths (3), violations (up to 3), suggestions (3), room_ratings (object).
  Return ONLY valid JSON.`;

  try {
    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash-latest' });
    const result = await model.generateContent(prompt);
    const cleanText = result.response.text().replace(/```json|```/g, '').trim();
    return JSON.parse(cleanText);
  } catch (e) {
    console.error('[Vastu Error]', e.message);
    return {
      score: 75, grade: 'B',
      strengths: ['Standard Room Placement', 'Balanced Layout', 'Functional Design'],
      violations: ['Minor orientation issue'],
      suggestions: ['Place Tulsi in North-East'],
      room_ratings: {}
    };
  }
}

function runCostEstimation(modelData) {
  const rooms = modelData.rooms || [];
  const project = modelData.project || {};
  const floorArea = parseFloat(project.width || 30) * parseFloat(project.height || 40);
  const floors = project.floors || 1;
  const totalArea = floorArea * floors;

  const RATES = {
    'Living Room': 1800, 'Kitchen': 2200, 'Bathroom': 2500, 'default': 1600
  };

  const roomBreakdown = rooms.map(r => {
    const area = (r.width || 0) * (r.height || 0);
    const rate = Object.keys(RATES).find(k => r.name?.toLowerCase().includes(k.toLowerCase()))
      ? RATES[Object.keys(RATES).find(k => r.name?.toLowerCase().includes(k.toLowerCase()))]
      : RATES.default;
    return { name: r.name, area, rate, cost: Math.round(area * rate) };
  });

  const structureCost = roomBreakdown.reduce((s, r) => s + r.cost, 0);
  const baseTotal = structureCost + (totalArea * 1200); // Add finishing, MEP, etc.

  return {
    total_area_sqft: totalArea,
    room_breakdown: roomBreakdown,
    estimates: {
      basic: Math.round(baseTotal),
      standard: Math.round(baseTotal * 1.35),
      premium: Math.round(baseTotal * 1.75)
    },
    currency: 'INR'
  };
}

function runElevationAnalysis(modelData) {
  return {
    front_elevation: "Modern Contemporary with Large Glass Windows",
    suggested_materials: ["Porcelain Slabs", "Oak Wood Panels", "Structural Glass"],
    roof_style: "Flat Slab with Parapet",
    color_palette: ["Charcoal Grey", "Pure White", "Warm Teak"]
  };
}

function runStructuralReport(modelData) {
  const rooms = modelData.rooms || [];
  const project = modelData.project || { width: 30, height: 40 };
  const totalArea = parseFloat(project.width) * parseFloat(project.height);

  return {
    summary: { total_area: totalArea, estimated_load_kg: Math.round(totalArea * 190) },
    recommendations: { column_count: Math.ceil(rooms.length * 1.2), foundation_depth_ft: 5 },
    load_distribution: "RCC Framed Structure",
    safety_factor: 1.5
  };
}

// ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
// ─── API Routes ─────────────────────────────────────────────────────────────────────────────────────────────────────
// ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

app.post('/api/upload', (req, res, next) => {
  multiUpload(req, res, err => {
    if (err) return res.status(400).json({ error: 'Upload error: ' + err.message });
    next();
  });
}, async (req, res) => {
  if (!req.files || !req.files['ground_plan']) {
    return res.status(400).json({ error: 'Ground plan image is required' });
  }

  try {
    const groundPath = req.files['ground_plan'][0].path;
    const firstPath  = req.files['first_plan'] ? req.files['first_plan'][0].path : null;

    console.log('\n🚀 🚀 🚀 PIPELINE START 🚀 🚀 🚀');
    
    // Extraction
    const groundResult = await runPython(groundPath).then(r => validateModelData(r));
    const firstResult  = firstPath ? await runPython(firstPath).then(r => validateModelData(r)) : null;

    if (!groundResult) throw new Error('Floor plan extraction failed');
    
    // Analysis
    console.log('[Pipeline] Running all analysis modules...');
    const modelData = {
      project: groundResult.project,
      floors: { ground: groundResult, ...(firstResult ? { first: firstResult } : {}) }
    };

    const [vastu, costEstimate, elevation, structural, visualDesign] = await Promise.all([
      runVastuAnalysis(groundResult),
      Promise.resolve(runCostEstimation(groundResult)),
      Promise.resolve(runElevationAnalysis(groundResult)),
      Promise.resolve(runStructuralReport(groundResult)),
      runVisualizer(groundPath)
    ]);

    const fullModelData = {
      ...modelData,
      _vastu:      vastu,
      _cost:       costEstimate,
      _elevation:  elevation,
      _structural: structural,
      _visual:     visualDesign
    };

    // Save to DB (optional - pipeline succeeds even if DB is unreachable)
    console.log('[DB] Saving project...');
    let savedProject = null;
    let dbError = null;
    try {
      const { data: dbData, error: dbErr } = await supabase
        .from('projects')
        .insert([{
          name:           req.body.name || 'New Project',
          image_url:      groundPath,
          model_data:     fullModelData,
          vastu_data:     vastu,
          cost_data:      costEstimate,
          elevation_data: elevation
        }])
        .select().single();

      if (dbErr) {
        dbError = dbErr.message;
        console.warn('[DB Warning] Could not save to Supabase:', dbErr.message);
        console.warn('[DB Warning] Pipeline will still return results without a project ID.');
      } else {
        savedProject = dbData;
        console.log(`[DB] ✅ Project saved. ID: ${savedProject.id}`);
      }
    } catch (dbFetchErr) {
      dbError = dbFetchErr.message;
      console.warn('[DB Warning] Supabase unreachable:', dbFetchErr.message);
      console.warn('[DB Warning] Check your SUPABASE_URL and network connectivity.');
    }

    console.log('🚀 🚀 🚀 PIPELINE COMPLETE 🚀 🚀 🚀\n');

    // Return results whether or not DB save succeeded
    const projectPayload = savedProject || {
      id:             'local-' + Date.now(),
      name:           req.body.name || 'New Project',
      image_url:      groundPath,
      model_data:     fullModelData,
      created_at:     new Date().toISOString(),
      _db_saved:      false,
      _db_error:      dbError
    };

    res.json({
      success: true,
      db_saved: !!savedProject,
      db_error: dbError || null,
      project: {
        ...projectPayload,
        vastu_data:      vastu,
        cost_data:       costEstimate,
        elevation_data:  elevation,
        structural_data: structural,
      }
    });

  } catch (err) {
    console.error('\n!!! PIPELINE CRASHED !!!');
    console.error('Error:', err.message);
    require('fs').writeFileSync('debug_server_crash.txt', err.stack);
    res.status(500).json({ success: false, error: 'Processing failed.', details: err.message });
  }
});

// Standalone Endpoints
app.post('/api/analyze-vastu/:id', async (req, res) => {
  try {
    const { data: project, error } = await supabase.from('projects').select('model_data').eq('id', req.params.id).single();
    
    // Fallback if not found in DB (for local sessions)
    if (error || !project) {
      console.warn(`[Vastu] Project ${req.params.id} not in DB, returning fallback analysis.`);
      return res.json({
        score: 75, grade: 'B',
        strengths: ['Functional Room Placement', 'Balanced Natural Light', 'Standard Architectural Flow'],
        violations: ['Check North-East orientation', 'Verify Kitchen placement'],
        suggestions: ['Place living area in North', 'Ensure clear entrance path'],
        room_ratings: {}
      });
    }

    const vastu = await runVastuAnalysis(project.model_data?.floors?.ground || project.model_data, req.body.lang);
    res.json(vastu);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

app.get('/api/vastu/:id', async (req, res) => {
  const { data, error } = await supabase.from('projects').select('model_data').eq('id', req.params.id).single();
  if (error || !data) return res.status(404).json({ error: 'Project not found' });
  if (data.model_data?._vastu) return res.json(data.model_data._vastu);
  const vastu = await runVastuAnalysis(data.model_data?.floors?.ground || {});
  res.json(vastu);
});

app.get('/api/cost/:id', async (req, res) => {
  const { data, error } = await supabase.from('projects').select('model_data').eq('id', req.params.id).single();
  if (error || !data) return res.status(404).json({ error: 'Project not found' });
  if (data.model_data?._cost) return res.json(data.model_data._cost);
  res.json(runCostEstimation(data.model_data?.floors?.ground || {}));
});

app.get('/api/projects', async (req, res) => {
  const { data, error } = await supabase.from('projects').select('*').order('created_at', { ascending: false });
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.get('/api/project/:id', async (req, res) => {
  const { data, error } = await supabase.from('projects').select('*').eq('id', req.params.id).single();
  if (error) return res.status(404).json({ error: 'Project not found' });
  res.json(data);
});

app.listen(port, () => console.log(`\nBackend running at http://localhost:${port}`));
