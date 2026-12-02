# theLook E-Commerce Analytics & Knowledge Catalog Bundle

Sample analytics repository for testing Knowledge Catalog GitHub PR publishing and GitHub Actions OKF synchronization.

## Repository Layout

- `models/` — BigQuery SQL staging and mart models for orders, items, revenue, and returns.
- `pipelines/commerce_kpis.py` — Python KPI reporting script referencing all five `thelook` tables (`orders`, `order_items`, `products`, `users`, `distribution_centers`).
- `docs/commerce_metrics_sop.md` — Commercial metric definitions, join keys, and order status rules.
- `catalog.yaml` & `bundle/` — Open Knowledge Format (OKF v0.2) context set bundle. Curates `orders`, `order_items`, and `products` alongside two concepts and one query template; `users` and `distribution_centers` are intentionally left uncurated in `bundle/` so an Enrichment run against the full dataset produces a PR diff updating existing entries and adding the missing tables.
- `.github/workflows/kc-sync.yml` — Runs `@google-cloud/kcmd push --dry-run` on pull requests targeting `main` and `@google-cloud/kcmd push` on merges to `main`.

## Retargeting to Another Project or Context Set

Default scope is `entryGroup.blessingb.us-central1.thelook-git-test` pointing at `blessingb.thelook` (`us`). To retarget to a non-`google.com` project for Workload Identity Federation testing:

```bash
./configure_scope.sh <PROJECT_ID> <REGION> <ENTRY_GROUP_ID> [BQ_LOCATION] [BQ_PROJECT] [BQ_DATASET]
# Example using the public dataset from another project:
./configure_scope.sh my-joonix-project us-central1 thelook-git-test us bigquery-public-data thelook_ecommerce
```

## Required GitHub Actions Variables

Set these under **Settings -> Secrets and variables -> Actions -> Variables**:

| Variable | Required | Value |
| :--- | :--- | :--- |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | Required | `projects/<PROJECT_NUMBER>/locations/global/workloadIdentityPools/<POOL_ID>/providers/<PROVIDER_ID>` |
| `GCP_SERVICE_ACCOUNT` | Required | `kc-github-sync-sa@<PROJECT_ID>.iam.gserviceaccount.com` |
| `GCP_PR_SERVICE_ACCOUNT` | Optional | Dedicated read-only SA for PR dry runs |
