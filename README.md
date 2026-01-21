# URL Shortener

A serverless URL shortener built with FastAPI, deployed on Google Cloud Platform using Terraform for infrastructure management and Azure DevOps for CI/CD.

## Tech Stack

- **Backend**: Python 3.12 with FastAPI
- **Database**: Google Cloud Firestore
- **Infrastructure**: Terraform
- **Deployment**: Google Cloud Run (containerized with Docker)
- **CI/CD**: Azure DevOps Pipelines
- **Container Registry**: Google Artifact Registry

## Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Client    │────▶│  Cloud Run  │────▶│  Firestore  │
└─────────────┘     └─────────────┘     └─────────────┘
                           ▲
                           │
┌─────────────┐     ┌──────┴──────┐
│ Azure DevOps│────▶│  Artifact   │
│  Pipelines  │     │  Registry   │
└─────────────┘     └─────────────┘
```

## API Endpoints

### Shorten a URL
```
POST /
Content-Type: application/json

{"url": "https://example.com/some/long/path"}
```
Returns an 8-character short code.

### Redirect
```
GET /{short_code}
```
Redirects (301) to the original URL, or returns 404 if not found.

## Project Structure

```
├── app/
│   ├── api.py                 # Main FastAPI application
│   └── api_no_firestore.py    # In-memory version for local dev
├── terraform/
│   ├── main.tf                # GCP resource definitions
│   ├── variables.tf           # Variable declarations
│   ├── terraform.tfvars       # Variable values
│   └── backend.conf           # Remote state configuration
├── .pipelines/
│   ├── app-pipeline.yml       # Build and deploy pipeline
│   └── infra-pipeline.yml     # Infrastructure pipeline
├── Dockerfile
├── requirements.txt
└── firebase.json              # Firestore emulator config
```

## Local Development

### Using in-memory storage
```bash
uvicorn app.api_no_firestore:app --reload --port 8080
```

### Using Firestore emulator
```bash
# Start the emulator
firebase emulators:start

# In another terminal, run the app
ENV=local uvicorn app.api:app --reload --port 8080
```

## Infrastructure

Terraform manages the following GCP resources:

- **Cloud Run Service** - Hosts the containerized application
- **Firestore Database** - Stores URL mappings
- **Artifact Registry** - Stores Docker images
- **Service Accounts** - Separate accounts for Cloud Run, app deployment, and infrastructure management

## CI/CD Pipelines

### App Pipeline
Triggered on changes to `app/` or `requirements.txt`:
1. Builds Docker image
2. Pushes to Artifact Registry
3. Deploys to Cloud Run

### Infrastructure Pipeline
Triggered on changes to `terraform/`:
1. Runs `terraform plan`
2. Applies changes (with manual approval)

## Dependencies

- fastapi 0.128.0
- uvicorn 0.40.0
- google-cloud-firestore 2.22.0
