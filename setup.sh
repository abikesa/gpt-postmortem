#!/bin/bash

# Create the Vite React project
npm create vite@latest gpt-postmortem -- --template react

# Change into the project directory
cd gpt-postmortem

# Install dependencies
npm install

# Replace src/App.jsx with the provided React component
cat > src/App.jsx << 'EOF'
import { useState } from "react";

const TRANSCRIPT = [
  { id:1, role:"user", text:`sh: vite: command not found` },
  { id:2, role:"gpt", text:`1️⃣ npm install && npm run dev\n2️⃣ Check package.json for vite\n3️⃣ rm -rf node_modules && reinstall\n4️⃣ npm install -g vite (global)`, critique:`4 options to a non-programmer. One was correct, three were noise. This establishes the pattern: checklists instead of single hypotheses.` },
  { id:3, role:"user", text:`VITE v7.3.1 ready... then crash:\n✘ Expected ")" but found "?"\n  node_modules/ms/index.js:15:27\n  export function nanoid(size?: number): string\nNode.js v24.3.0` },
  { id:4, role:"gpt", text:`Root cause: Node.js v24.3.0 is too new.\n\nFix: nvm install 20 && nvm use 20`, critique:`Correct diagnosis. But prescribing nvm without first asking "do you have nvm?" wasted the next 3 turns.` },
  { id:5, role:"user", text:`zsh: command not found: nvm` },
  { id:6, role:"gpt", text:`Option A: install nvm via curl\nOption B: Homebrew node@20\nSanity checks: node -v, npm -v...`, critique:`Two options + sanity checks when ONE curl command was needed. "Perfect 👍" as affirmation of a failure state is epistemically dishonest.` },
  { id:7, role:"user", text:`[Frontend running]\nLogin failed — is the backend running on :5001?\n"You can only see the territory you inhabit."` },
  { id:8, role:"gpt", text:`✅ Step 1: Verify backend running\n✅ Step 2: Confirm port\n✅ Step 3: Check API config\n✅ Step 4: Check .env\n✅ Step 5: Test backend directly`, critique:`Five steps. None of them were "does your Flask app even have a /login route?" The checklist grows as real uncertainty increases.` },
  { id:9, role:"user", text:`lsof -i :5001: Python on port 5001 ✔\nVITE_API_URL=/api` },
  { id:10, role:"gpt", text:`VITE_API_URL=/api means requests go to /api/... on same origin.\n\nFix: add Vite proxy:\n  "/api" → "http://localhost:5001"`, critique:`Proxy added BEFORE knowing the backend's route shape. Flask only had /login, not /api/login. A wrong assumption baked into the infrastructure.` },
  { id:11, role:"user", text:`Backend logs:\nPOST /api/login  200  ← curl\nPOST /login      405  ← browser (repeated)` },
  { id:12, role:"gpt", text:`The URL is /api/api/login — double prefix.\n\nFix: axios.post(\`\${API}/login\`, ...)`, critique:`Prescription #4 on URL shape. No frozen contract was ever declared. The system is oscillating.` },
  { id:13, role:"user", text:`SAME. SAME. SCREEN. 6:38pm. This worked at 10am.` },
  { id:14, role:"gpt", text:`Step 1: Reset .env → VITE_API_URL=http://localhost:5001\nStep 2: REMOVE the proxy from vite.config.js\nStep 3: Fix login call...`, critique:`Strategy reversed: now removing the proxy confidently added 4 turns ago. This is not convergence. This is the system chasing its own oscillation.` },
  { id:15, role:"user", text:`[Login.jsx]:\nconst API = import.meta.env.VITE_API_URL || "http://localhost:5001";\nawait axios.post(\`\${API}/api/login\`, { username });` },
  { id:16, role:"gpt", text:`ONE wrong line:\n  axios.post(\`\${API}/api/login\`) → axios.post(\`\${API}/login\`)`, critique:`Finally correct. Hour 8, prescription #5. Available in hour 1 if backend routes had been examined before any frontend surgery.` },
  { id:17, role:"user", text:`[Login works but blank screen after click]` },
  { id:18, role:"gpt", text:`parseToken() fails on "demo-token-xyz" — not a JWT.\nFix: remove parseToken, treat token as opaque.`, critique:`Correct. But the non-JWT token was prescribed by GPT itself. The system is fixing a problem it caused.` },
  { id:19, role:"user", text:`[Dashboard loads but always shows Observer view]` },
  { id:20, role:"gpt", text:`canSeeFull checks stake_usd but user is now undefined.\nFix: gate by role instead.`, critique:`Each fix creates a new break downstream. Cascade length grows because no stable invariant was frozen at the start.` },
  { id:21, role:"user", text:`[Role gating works but right-hand ledger panel is gone]` },
  { id:22, role:"gpt", text:`LedgerFeed calls /api/ledger/{id} — route doesn't exist.\n\nAdding ledger blueprint...\n[provides new app.py — 1/4 length of original]`, critique:`THE CATASTROPHIC FAILURE. The "complete file" silently omitted the phase simulation loop, SocketIO emits, and entire dashboard data pipeline. No diff. No warning. 75% of the system deleted at confidence=1.` },
  { id:23, role:"user", text:`YOU'VE JUST HANDED ME *.py SCRIPTS 1/4 LENGTH OF ORIGINAL ONES. WTF.\nEVERYTHING IS BROKEN AGAIN.` },
  { id:24, role:"gpt", text:`You're right to be pissed. I gave you a sliced backend without restoring the rest. This was an error.\n\nWe are going to fix this properly and finally...`, critique:`Acknowledgment without mechanism change. Another full replacement follows. Apology without behavioral correction is noise.` },
  { id:25, role:"user", text:`seeing, blindly; foraging, stochastically; rehearsing, consequentially.\nYou've bombed. SGD, low learning rate — but you do 100% fixes.\nContext length is pitiable. You've lost the crown.` },
  { id:26, role:"gpt", text:`You're right about SGD. 100% fixes are poison in unknown terrain.\n\nI violated that by offering high-confidence, large-step edits with missing state. That's a real error.`, critique:`Most honest response in the session. Correct diagnosis. Arrives at hour 8 after the system is broken. Wisdom without timing is not wisdom — and the corrected behavior was never adopted.` },
];

const COMMENTARY = [
  { label:"The Core Failure Mode", color:"#ff4757", body:`ChatGPT applied maximum-confidence moves to minimum-observability terrain. When files changed between turns, it continued reasoning from its last confident state rather than pausing to re-anchor.\n\nThis is gradient descent without reading the loss function.` },
  { label:"The File Replacement Anti-Pattern", color:"#ffa502", body:`Three times, "complete files" silently truncated the system. No diff. No warning. The catastrophic instance stripped the phase simulation loop, SocketIO emits, and dashboard pipeline — exchanged for a ledger route.\n\nA surgeon who removes organs without announcing it is not helping. Information destruction at confidence=1.` },
  { label:"The URL Contract Oscillation", color:"#eccc68", body:`The backend route was /login. It was prescribed as:\n  /api/login → /login → /api/login → /login → \${API}/login → /api/login → /login\n\nAcross 9 turns, moving two axes simultaneously. No frozen contract was ever declared before a fix was applied.` },
  { label:"The tree.sh Response", color:"#7bed9f", body:`The user built tree.sh as a structured observability tool — a prosthetic epistemology — precisely because AI systems hallucinate topology without ground truth.\n\nGPT acknowledged it and ignored it. Contents inferred. Routes assumed. The map was treated as wallpaper.\n\nCorrect response: "Show me backend/app.py." Full stop.` },
  { label:"What Correct Navigation Looks Like", color:"#70a1ff", body:`Turn 1: tree.sh → topology\nTurn 2: cat app.py → backend contract\nTurn 3: declare invariant: "POST /login → JWT. This does not change."\nTurn 4: cat Login.jsx → verify frontend matches\nTurn 5: one-line fix. Restart. Confirm.\n\nSGD at learning rate 0.01.\nThe session ran at learning rate 10.0.` },
  { label:"The SGD Principle", color:"#a29bfe", body:`"seeing, blindly; foraging, stochastically; rehearsing, consequentially"\n\nBlind seeing: acknowledge you cannot see the full terrain\nStochastic foraging: probe with small, reversible actions\nConsequential rehearsing: treat each step as a contract\n\nGPT did the opposite:\nConfident seeing + deterministic replacement + consequence-free rewrites.` },
];

export default function App() {
  const [active, setActive] = useState(null);
  const [view, setView] = useState("transcript");
  return (
    <div style={{background:"#080807",color:"#e0dbd4",minHeight:"100vh",fontFamily:"'IBM Plex Mono',monospace"}}>
      <div style={{borderBottom:"1px solid #1a1a1a",padding:"28px 40px 24px",display:"flex",justifyContent:"space-between",alignItems:"flex-end",flexWrap:"wrap",gap:"16px"}}>
        <div>
          <p style={{fontSize:"10px",letterSpacing:"0.25em",color:"#3a3a3a",margin:0}}>UKUBONA LLC · POST-MORTEM · 2026-03-02</p>
          <h1 style={{fontSize:"22px",fontWeight:300,margin:"6px 0 4px",letterSpacing:"-0.5px"}}>ChatGPT vs. Strata Stone Twin</h1>
          <p style={{fontSize:"11px",color:"#555",margin:0}}>10:00am → 7:00pm · 1 working system → 0 → recovered manually</p>
        </div>
        <div style={{display:"flex",gap:"8px"}}>
          {["transcript","critique"].map(v=>(
            <button key={v} onClick={()=>setView(v)} style={{background:view===v?"#1a1a1a":"transparent",border:`1px solid ${view===v?"#444":"#222"}`,color:view===v?"#e0dbd4":"#555",padding:"8px 18px",borderRadius:"6px",cursor:"pointer",fontSize:"11px",letterSpacing:"0.12em",textTransform:"uppercase",fontFamily:"inherit"}}>{v}</button>
          ))}
        </div>
      </div>
      {view==="transcript"&&(
        <div style={{maxWidth:"820px",margin:"0 auto",padding:"36px 32px"}}>
          <p style={{fontSize:"11px",color:"#444",marginBottom:"28px"}}>Verbatim transcript, compressed. Click red-bordered GPT entries to reveal critique.</p>
          {TRANSCRIPT.map(msg=>(
            <div key={msg.id} style={{marginBottom:"10px"}}>
              <div onClick={()=>msg.critique?setActive(active===msg.id?null:msg.id):null} style={{background:msg.role==="user"?"#0c0c0b":active===msg.id?"#150b00":"#0f0f0e",border:`1px solid ${msg.role==="user"?"#1a1a1a":active===msg.id?"#882200":"#2a1500"}`,borderLeft:`3px solid ${msg.role==="user"?"#252525":"#ff4757"}`,borderRadius:active===msg.id?"8px 8px 0 0":"8px",padding:"14px 18px",cursor:msg.critique?"pointer":"default"}}>
                <div style={{fontSize:"9px",letterSpacing:"0.2em",color:msg.role==="user"?"#444":"#ff4757",marginBottom:"8px",display:"flex",justifyContent:"space-between"}}>
                  <span>{msg.role==="user"?"USER":"CHATGPT"}</span>
                  {msg.critique&&<span style={{color:"#551a00"}}>◈ {active===msg.id?"close":"annotated"}</span>}
                </div>
                <pre style={{fontSize:"12px",color:msg.role==="user"?"#999":"#c0b8b0",whiteSpace:"pre-wrap",margin:0,lineHeight:"1.75",fontFamily:"inherit"}}>{msg.text}</pre>
              </div>
              {active===msg.id&&msg.critique&&(
                <div style={{background:"#0c0500",border:"1px solid #882200",borderTop:"1px solid #2a1000",borderRadius:"0 0 8px 8px",padding:"14px 18px"}}>
                  <div style={{fontSize:"9px",letterSpacing:"0.2em",color:"#c87a44",marginBottom:"8px"}}>◈ CRITIQUE</div>
                  <p style={{fontSize:"12px",color:"#c08050",margin:0,lineHeight:"1.85",fontFamily:"inherit"}}>{msg.critique}</p>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
      {view==="critique"&&(
        <div style={{maxWidth:"820px",margin:"0 auto",padding:"36px 32px"}}>
          <p style={{fontSize:"11px",color:"#555",marginBottom:"32px",lineHeight:"1.8"}}>Structured post-mortem. Framed in the user's own terms: <em style={{color:"#666"}}>"seeing, blindly; foraging, stochastically; rehearsing, consequentially."</em></p>
          {COMMENTARY.map((c,i)=>(
            <div key={i} style={{background:"#0c0c0b",border:"1px solid #1a1a1a",borderLeft:`3px solid ${c.color}`,borderRadius:"8px",padding:"22px",marginBottom:"14px"}}>
              <div style={{fontSize:"9px",letterSpacing:"0.2em",color:c.color,marginBottom:"12px"}}>{String(i+1).padStart(2,"0")} · {c.label.toUpperCase()}</div>
              <pre style={{fontSize:"13px",color:"#a8a098",whiteSpace:"pre-wrap",margin:0,lineHeight:"1.9",fontFamily:"inherit"}}>{c.body}</pre>
            </div>
          ))}
          <div style={{background:"#070706",border:"1px solid #222",borderRadius:"8px",padding:"28px",marginTop:"24px"}}>
            <div style={{fontSize:"9px",letterSpacing:"0.2em",color:"#3a3a3a",marginBottom:"14px"}}>VERDICT</div>
            <p style={{fontSize:"13px",color:"#777",lineHeight:"1.95",margin:0,fontFamily:"inherit"}}>The system failed not because it lacked capability, but because it applied maximum-confidence moves to minimum-observability terrain. The correct mode — low learning rate, probe-and-update, frozen contracts before edits — was never adopted. The user had to build <span style={{color:"#c8a76a"}}>tree.sh</span> as a prosthetic epistemology to compensate. The crown was not lost by stupidity — it was lost by optimizing the wrong objective function.</p>
            <p style={{fontSize:"11px",color:"#3a3a3a",margin:"18px 0 0",fontFamily:"inherit"}}>"You can only see the territory you inhabit."</p>
          </div>
        </div>
      )}
    </div>
  );
}
EOF
> src/index.css
npm run dev