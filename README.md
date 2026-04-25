---
title: Nexus Intelligence — Adversarial Security Reasoning Environment
emoji: 🛡️
colorFrom: purple
colorTo: indigo
sdk: docker
pinned: true
---

# 🛡️ Nexus Intelligence: The Adversarial Security Reasoning Environment

> **One-Line Research Contribution**: *We built an RL environment where an AI agent investigates vulnerabilities in an unreliable world — it learns not just to find the answer, but to verify information across sources and calibrate its confidence.*

**"The average CVE sits unprocessed for weeks because analysts don't trust conflicting data sources — we train an agent specifically for that uncertainty."**

---

## 🧠 The Innovation: Why This Is Novel

Every existing security AI system assumes the information environment is **honest**. NVD returns correct data. Advisory databases are accurate. Repository lookups return real versions.

**Ours doesn't.**

Our environment deliberately injects **semantically plausible misinformation** into tool outputs ~25% of the time — wrong patch versions, ecosystem-adjacent package swaps, misattributed methods — and trains the agent to:

1. **Cross-verify** across multiple sources before trusting any single result
2. **Calibrate its confidence** based on how much it actually verified (Brier score reward)
3. **Detect inconsistencies** rather than accept the first answer it finds

This is the gap no existing work addresses. We close it.

---

## 📐 MDP Formulation

```
Environment = CVE Investigation Workspace

State (S) = {
  cve_id,
  difficulty_level,        # easy | medium | hard | expert
  step_count,
  known_info (partial or full),
  tool_call_history,
  sources_consulted,
  source_agreement_tracker
}

Action (A) = {
  search_nvd,              # Search NVD database (may be corrupted)
  fetch_advisory,          # Fetch GitHub advisory (may be corrupted)
  lookup_gav,              # Extract GAV coordinates (may be corrupted)
  search_method,           # Find vulnerable method (may be corrupted)
  scan_code,               # Scan code for invocation 
  simulate_exploit,        # 3-step exploit oracle (NEVER corrupted)
  suggest_patch,           # Propose remediation (expert only)
  submit                   # End episode with answer + confidence
}

Reward (R) = correctness         (+0.10 to +0.40)
           + calibration (Brier)  (+0.00 to +0.15)
           + cross_verification   (+0.00 to +0.10)
           - hallucination        (-0.15)
           - early_submission     (-0.10)
           + patch_quality        (+0.10, expert only)
```

---

## 🔬 Research Grounding

Our design extends prior work in three ways:

| Paper | Gap Identified | Our Extension |
|-------|---------------|---------------|
| Hu et al. (2020) | Assumes full network observability | We introduce **partial observability** as a first-class environment property |
| Memarian et al. (SORS, 2021) | Reward shaping preserves optimal policies | We apply this to **calibration** — shaping confidence alongside correctness |
| Komaragiri et al. (2022) | Conflicting data sources cause 25% slower fix times | We train agents **against this failure mode** via structured information corruption |

The **unreliable world engine** and **confidence-gated submission** are novel contributions not present in prior literature.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│               FRONTEND (Next.js)                │
│  - Live investigation dashboard                 │
│  - Episode replay viewer                        │
│  - Training curve visualizer                    │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│           FASTAPI BACKEND (Python)              │
│  OpenEnv compliant: /reset  /step  /state       │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│              ENVIRONMENT CORE                   │
│  ┌──────────┐  ┌──────────┐  ┌───────────────┐  │
│  │  Tasks   │  │  Tools   │  │   Graders     │  │
│  │ 4 CVEs   │  │ 8 tools  │  │ Brier score   │  │
│  │ 4 levels │  │ corrupt  │  │ Cross-verify  │  │
│  └──────────┘  └──────────┘  └───────────────┘  │
│  ┌────────────────────────────────────────────┐  │
│  │       UNRELIABLE WORLD ENGINE              │  │
│  │  - 75% clean / 15% minor / 10% major      │  │
│  │  - Semantic plausibility (not random)      │  │
│  │  - Oracle tools never corrupted            │  │
│  └────────────────────────────────────────────┘  │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│              LLM AGENT LAYER                    │
│  Qwen 2.5 72B via HuggingFace (100% free)      │
│  TRL + GRPO for policy optimization             │
└─────────────────────────────────────────────────┘
```

---

## 📊 Expected Training Evidence (Baseline → Trained)

| Behavior | Baseline (untrained) | Trained |
|----------|---------------------|---------|
| Tool calls per episode | 1-2 | 3-5 |
| Sources consulted | 1 | 2+ |
| Submission step | Early (step 2-3) | Late (step 6-7) |
| Confidence when wrong | 0.7-0.9 (overconfident) | 0.3-0.5 (calibrated) |
| Confidence when right | 0.5-0.7 (underconfident) | 0.8-0.9 (calibrated) |
| Average reward | ~0.2 | ~0.7 |

**Three curves to show**:
1. Episode reward over training steps (↑)
2. Brier score over training steps (↓ = better calibration)
3. Cross-verification rate over training steps (↑)

---

## 🛠️ Tech Stack

- **Backend**: Python 3.11, FastAPI, Uvicorn, Pydantic V2
- **Frontend**: Next.js (App Router), React, Tailwind CSS
- **AI**: Hugging Face Serverless APIs (Qwen 2.5 72B-Instruct, 100% free)
- **Training**: TRL + GRPO + Unsloth (QLoRA)
- **Tests**: 15-test comprehensive suite (`test_env.py`)

---

## 🚀 Quick Start

```bash
# Clone
git clone https://github.com/your-username/github-vuln-scanner.git
cd github-vuln-scanner

# Install
npm install              # Frontend
pip install -r requirements.txt  # Backend

# Configure
echo "HF_TOKEN=your_huggingface_token" > .env.local

# Run Backend (port 7860)
python -m server.app

# Run Frontend (port 3000, separate terminal)
npm run dev

# Run Tests
python test_env.py       # Expected: ALL 15 TESTS PASSED

# Run Inference
HF_TOKEN=your_token python inference.py
```

---

## ✅ Verification

```bash
# 1. Environment + All Novel Features
python test_env.py
# → ALL 15 TESTS PASSED (corruption, calibration, cross-verification, partial observability)

# 2. OpenEnv Compliance
openenv validate

# 3. Baseline Inference
python inference.py
# → [START] [STEP] [END] format for all 4 tasks
```

---

## 📝 Reward Decomposition

| Component | Weight | What It Measures |
|-----------|--------|-----------------|
| Correctness | 0.10–0.40 | Does the answer match ground truth? |
| Calibration (Brier) | 0.00–0.15 | Is confidence aligned with accuracy? |
| Cross-Verification | 0.00–0.10 | Did agent query ≥2 agreeing sources? |
| Hallucination | -0.15 | Did agent submit a non-existent package? |
| Early Submit | -0.10 | Did agent rush without investigating? |
| Coverage | 0.00–0.10 | Did agent use all required tool types? |
| Patch Quality | 0.00–0.10 | Did agent suggest correct remediation? (expert only) |

---

*Built for the Meta × Scaler OpenEnv Hackathon 2025. Powered by PyTorch, Hugging Face, and the belief that AI should earn your trust, not assume it.*
