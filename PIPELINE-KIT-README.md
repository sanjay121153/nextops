# nextops pipeline kit

Copy the contents of this folder into the ROOT of your nextops repository (see the guide, Step 3). This file is named PIPELINE-KIT-README.md so it does not overwrite your own README.md.

| Path | What it is |
|------|------------|
| `azure-pipelines/nextops-app-pipeline.yml` | App pipeline: Maven build, JUnit, SonarQube, Black Duck, deploy DEV then QA (release/*) and PROD (main) |
| `azure-pipelines/infra-ci.yml` | Pull request checks for Terraform: fmt, validate, TFLint, Checkov, Infracost, read-only plan |
| `azure-pipelines/infra-cd.yml` | Creates or changes DEV, QA, PROD infrastructure with plan, approval, apply |
| `azure-pipelines/templates/` | Shared building blocks used by the three pipelines (each file explains itself) |
| `infra/` | Terraform: parent module + child modules `network` and `vm`, per-environment `envs/*.tfvars`, `backend/*.hcl` |
| `scripts/` | `tf.sh` (Terraform wrapper), `infracost-gate.sh`, `bootstrap-tfstate.ps1` / `.sh` (one-time state storage) |
| `.checkov.yaml`, `infra/.tflint.hcl` | Tool settings |
| `.gitattributes` | Forces LF line endings (needed because you edit on Windows) |
| `gitignore-snippet.txt` | Lines to append to your existing `.gitignore` |
| `docs/` | Diagrams |

Every YAML, script and Terraform file starts with a comment that says what it does, and every stage, job and
step has a comment above it.

Assumptions: Java 17 + Maven (`pom.xml` at the repository root; change `appDir` in the app pipeline if not),
the app is a runnable jar that listens on port 8080, and a health URL that returns HTTP 200
(default `/actuator/health`, change `health_path` in `infra/variables.tf` if different).
