# OpsNest — Parallel workstreams

Snapshot: E1 + E2 done (7/27 stories). Assignments: Ali Raghouli → `PROJ-33/36`, LAJANE Mouad → `PROJ-40/43`.

**How to read:** each box is a swimlane (epic). Horizontal flow inside a lane is sequential; arrows between lanes are dependencies (source must finish first). Lanes with no incoming arrows yet can run in parallel *now*. Convergence points — stories needing several lanes finished — are `PROJ-57` (deploy), `PROJ-86` (rebuild test) and `PROJ-88` (final report).

```mermaid
flowchart LR
    subgraph E1E2["E1 Application + E2 Terraform — DONE"]
        DONE["US-01 to US-07 done<br/>app, tests, Docker, Terraform, EC2, cost guardrails"]
    end

    subgraph E3["E3 — Cluster"]
        P33["PROJ-33 Ansible base<br/>Ali"]
        P36["PROJ-36 k3s server<br/>Ali"]
        P40["PROJ-40 worker join<br/>Mouad"]
        P43["PROJ-43 kubeconfig + validation<br/>Mouad"]
        P33 --> P36 --> P40 --> P43
    end

    subgraph E4["E4 — Jenkins CI/CD"]
        P47["PROJ-47 Install Jenkins"]
        P51["PROJ-51 Pipeline test stage"]
        P54["PROJ-54 Build + push image"]
        P57["PROJ-57 Deploy stage"]
        P60["PROJ-60 Hardening + rollback"]
        P47 --> P51
        P47 --> P54
        P51 --> P57
        P54 --> P57
        P57 --> P60
    end

    subgraph E5["E5 — Kubernetes"]
        P64["PROJ-64 Namespace / ConfigMap / Secret"]
        P66["PROJ-66 Deployment + Service"]
        P69["PROJ-69 Ingress"]
        P71["PROJ-71 Rolling updates + HPA (stretch)"]
        P64 --> P66 --> P69
        P66 --> P71
    end

    subgraph E6["E6 — Monitoring"]
        P74["PROJ-74 kube-prometheus-stack"]
        P76["PROJ-76 App metrics + dashboard"]
        P79["PROJ-79 Loki logs (stretch)"]
        P74 --> P76
        P74 --> P79
    end

    subgraph E7["E7 — Documentation & delivery"]
        P82["PROJ-82 Architecture diagram"]
        P84["PROJ-84 Reproduction guide"]
        P86["PROJ-86 Full rebuild test"]
        P88["PROJ-88 Final report + presentation"]
        P84 --> P86 --> P88
    end

    DONE --> P33
    P43 --> P64
    P54 -.-> P66
    P43 --> P57
    P66 --> P57
    P66 --> P74
    P57 --> P86
    P74 --> P86
    P60 -.-> P84
    P76 -.-> P84

    classDef done fill:#1f7a3d,color:#ffffff,stroke:#14532d
    classDef ready fill:#f59e0b,color:#111111,stroke:#92400e
    classDef stretch fill:#e5e7eb,color:#374151,stroke:#6b7280
    class DONE done
    class P33,P82 ready
    class P71,P79 stretch
```

## Parallel now

- **Ready to start (dependencies done):** `PROJ-33` Ansible base (Ali) ∥ `PROJ-82` architecture diagram (anyone)
- **Author ahead of the demo:** Ansible k3s roles (`PROJ-36/40`), Jenkins setup script (`PROJ-47`) and Jenkinsfile (`PROJ-51`), k8s manifests (`PROJ-64/66`) — all syntax-checkable locally before their cluster/Jenkins dependencies land
- **Next parallel pair after `PROJ-33`:** `PROJ-36` (k3s server) ∥ `PROJ-47` (Jenkins install)
- **After `PROJ-66`:** `PROJ-69` Ingress ∥ `PROJ-71` HPA ∥ `PROJ-74` Prometheus stack; then `PROJ-76` ∥ `PROJ-79`
- **Droppable under time pressure:** stretch stories `PROJ-71` (HPA) and `PROJ-79` (Loki), 6 points total

Solid arrows are hard dependencies from the story descriptions; dotted arrows from `PROJ-54` (image pushed) and into `PROJ-84` (all infrastructure stories) are representative — `PROJ-84` officially depends on every infrastructure story, and `PROJ-88` on everything.

Legend: 🟩 done · 🟧 ready now · ⬜ stretch. Instances are stopped (credits) — `./scripts/start.sh` before node work; teammates reach nodes at the IPs it prints (SSH key-only, port 22 open, see README).
