# Takenworks GCP Infrastructure (`takenworks-gcp`)

Terraform infrastructure and static hub (**Takenworks Nucleus**) for Google Cloud Platform (GCP), built around the **Always Free** `e2-micro` tier in `us-central1` with **NGINX** and a **WireGuard** site-to-homelab tunnel to `nomad3`.

---

## Account & Billing Overview

| Item | Value |
| :--- | :--- |
| **GCP Account** | `mustang232@gmail.com` |
| **Billing Account** | `My Billing Account` (`01B728-18819E-104DB6`) — Active / Open |
| **Primary Region / Zone** | `us-central1` (Iowa) / `us-central1-a` (Always Free eligible) |
| **Free Trial** | 90-day / $300 credit (new GCP billing account) |

### GCP Projects

| Project Name | Project ID | Project Number | Billing Enabled | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **FreePlusIP** *(renamed from My First Project)* | `project-e42e9b0e-0408-466d-a83` | `238012392335` | Yes (`01B728-18819E-104DB6`) | Hosts the Always Free `e2-micro` NGINX + WireGuard VM (`free-nginx-vm`) |
| **Default Gemini Project** | `gen-lang-client-0801134845` | `392888302765` | No | Default Gemini API client project |
| **Minecraft** | `minecraft-500016` | `62670688835` | No | Minecraft project placeholder |

---

## Estimated Current Monthly Costs

| Resource | Specification | During 90-Day $300 Trial | After Trial (Ongoing) |
| :--- | :--- | :--- | :--- |
| **Compute Engine VM** | 1× `e2-micro` in `us-central1-a` | $0.00 (covered) | **$0.00 / mo** (Always Free, up to 730 hrs) |
| **Boot Disk** | 30 GB `pd-standard` (Standard Persistent Disk) | $0.00 (covered) | **$0.00 / mo** (Always Free, ≤ 30 GB) |
| **Network Egress** | `STANDARD` network tier | $0.00 (covered) | **$0.00 / mo** (200 GB/mo free egress) |
| **Network Ingress** | Inbound HTTP/HTTPS/WireGuard | $0.00 | **$0.00 / mo** (unlimited) |
| **External IPv4 Address** | 1× in-use ephemeral public IPv4 (`$0.005/hr`) | $0.00 (covered by trial credit) | **~$3.65 / mo** *(or $0.00 if `assign_public_ip = false`)* |
| **Estimated Total** | | **$0.00 / mo** | **~$3.65 / mo** |

---

## Architecture

- **Terraform Module:** [`modules/free-nginx-vm/`](modules/free-nginx-vm/)
  - Provisions `free-nginx-vm` (`e2-micro`, Debian 12, `30 GB pd-standard`, Shielded VM enabled, OS Login enabled).
  - Configures VPC firewall rules for HTTP (`80`), HTTPS (`443`), and IAP-only SSH (`22` from `35.235.240.0/20`).
  - Installs **NGINX** and deploys the **Takenworks Nucleus** static hub ([`site/index.html`](site/index.html)) and **Games Nucleon** ([`site/games.html`](site/games.html)) with `/healthz` health check, reverse-proxying **`/city`** (`takenworks.com/city` → `http://192.168.1.56/` over WireGuard), **`/whit`** (`takenworks.com/whit` → `http://3.140.114.96/` on AWS), **`/games-hub`** (`http://192.168.1.63/`), **`/doom`** (`http://192.168.1.64/`), and **`/books`** (`takenworks.com/books` → `http://192.168.1.65/` over WireGuard).
  - Installs **WireGuard** (`wireguard`, `wireguard-tools`) and configures `wg0` (`10.88.0.6/24`) peered with `nomad3-wg-con` (`10.88.0.1/24` on UDP `51820`), routing `10.88.0.0/24` and `192.168.1.0/24` over the tunnel while keeping public HTTP/SSH on the default interface.

---

## Related Takenworks Repositories & Projects

| Project / Repo | Platform / Focus | Link |
| :--- | :--- | :--- |
| **Takenworks GCP (`takenworks-gcp`)** | GCP Always Free NGINX + WireGuard + Takenworks Nucleus | [github.com/mustang232/takenworks-gcp](https://github.com/mustang232/takenworks-gcp) |
| **Takenworks AWS (`takenworks-aws`)** | AWS `us-east-2` Terraform, SD-WAN edge, & WHIT hosting | [github.com/mustang232/takenworks-aws](https://github.com/mustang232/takenworks-aws) |
| **Takenworks WHIT (`takenworks-WHIT`)** | Multiplayer WikiHow comedy party game (*What the Hell Is That?*) | [github.com/mustang232/takenworks-WHIT](https://github.com/mustang232/takenworks-WHIT) |
| **Takenworks Books (`takenworks-books`)** | Noir-fantasy fiction (*Quiet in the Spire* on Vespera IX) | [github.com/mustang232/takenworks-books](https://github.com/mustang232/takenworks-books) |
| **Takenworks AI (`takenworks-ai`)** | Local `twai` router, Ollama GPU workers, & RAG hub | [github.com/mustang232/takenworks-ai](https://github.com/mustang232/takenworks-ai) |
| **Takenworks SD-WAN (`takenworks-sdwan`)** | Multi-site WireGuard / SD-WAN control plane | [github.com/mustang232/takenworks-sdwan](https://github.com/mustang232/takenworks-sdwan) |
| **Terraform Workspaces (`terraform`)** | Utility & homelab Terraform stacks | [github.com/mustang232/terraform](https://github.com/mustang232/terraform) |

---

## Deploy & Validate

```bash
cd /Users/ogremac/git/takenworks-gcp
cp terraform.tfvars.example terraform.tfvars
# Populate wireguard_private_key and wireguard_preshared_key in terraform.tfvars

terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
terraform apply
```
