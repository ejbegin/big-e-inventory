# Big E Inventory — Agent Guidelines

## Production Environment (`familybrain`)
- **Production runs 24/7 on `familybrain` (`/opt/big-e-inventory`, `big-e-inventory.service`)**:
  - LAN: `http://192.168.1.10:8085/`
  - Tailscale: `https://familybrain.tail847443.ts.net:8443/`
- **NEVER run production servers locally on Windows/macOS.**
- **Secrets & Live Data**: `.env` (`SQUARE_ACCESS_TOKEN`, `SQUARE_ENVIRONMENT`, Google OAuth keys) and live cache files (`sales_2026_cache.json`, `historical_sales_cache.json`) live on `familybrain` at `/opt/big-e-inventory/`, not on workstations.

## Querying Square Sales & Inventory from Antigravity
When asked for a Square sales summary, demand forecast, or inventory status from a workstation:
1. Run read-only queries over SSH against the production environment on `familybrain` using `.venv/bin/python`:
   ```bash
   ssh familybrain "cd /opt/big-e-inventory && .venv/bin/python -c '...'"
   ```
   (Square credentials in `.env` and cached sales JSON files are already present there.)
2. Or query the live Flask endpoints on `http://192.168.1.10:8085/` / `http://100.64.115.12:8085/` when appropriate.

## Continuous Deployment
- Windows: `.\tools\deploy.ps1`
- macOS / Linux: `./tools/deploy.sh`
