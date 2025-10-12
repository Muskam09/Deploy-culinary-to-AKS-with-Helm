# Culinary Platform on Kubernetes (AKS)
This is a comprehensive Full-Stack project deployed to Azure Kubernetes Service (AKS) utilizing modern DevOps practices. The goal of this repository is to demonstrate the skills required to build, deploy, and monitor complex cloud-native applications following Infrastructure as Code (IaC) and CI/CD principles.

# 🏛️ Architecture
The project features a microservice-oriented architecture where each component is containerized and deployed independently.
Core Component Interaction:
  1. Terraform provisions all the necessary infrastructure in Azure: an AKS cluster, an Azure Container Registry (ACR), and resources for state management.
  2. GitHub Actions (CI/CD) automatically builds Docker images for the frontend and backend upon code changes, pushes them to ACR, and deploys updates to AKS using Helm.
  3. An Ingress Controller receives all external traffic and routes it to the appropriate services: `/` is directed to the frontend, and `/api/` is directed to the backend.
  4. The Backend (Django) handles business logic and communicates with a PostgreSQL database.
  5. Prometheus scrapes metrics from all cluster components, and Grafana provides interactive dashboards to visualize them.

# ✨ Key Features
* **Infrastructure as Code (IaC):** All cloud infrastructure (AKS, ACR) is managed declaratively using Terraform, ensuring reproducibility and version control.
* **Containerization:** The backend (Django) and frontend (React) are packaged into optimized Docker images.
* **Orchestration:** Applications are deployed in Azure Kubernetes Service (AKS) and managed with the Helm package manager. Each component (backend, frontend, DB) has its own independent Helm chart.
* **CI/CD Automation:** Two independent pipelines are built with GitHub Actions that trigger on changes in their respective directories (backend/, frontend/), automatically building images and updating deployments.
* **Monitoring:** A Prometheus + Grafana stack is deployed for real-time collection and visualization of application and cluster performance metrics.
* **Security:** Secrets (API keys, passwords) are not hardcoded but are passed into pipelines via GitHub Secrets and managed in the cluster using Kubernetes Secrets.

# 🛠️ Tech Stack
| Category | Technology |
| ------------- | ------------- |
| Cloud & DevOps  | Azure, AKS, Terraform, Docker, Helm, Kubernetes, GitHub Actions, NGINX Ingress  |
| Frontend  | JavaScript, React, Vite  |
| Database  | PostgreSQL (deployed via a StatefulSet)  |
| Monitoring  | Prometheus, Grafana  |

# 🚀 Getting Started
Prerequisites
* Azure CLI
* Terraform (version ~1.9.0)
* Kubectl
* Helm
* Docker

1. Deploy Infrastructure (Terraform)
  1. Navigate to the terraform/ directory.
  2. Create a terraform.tfvars file and populate it with your credentials (Subscription ID, Service Principal secrets, etc.).
  3. Important: Manually create an Azure Storage Account to store the Terraform state file.
  4. Run the following commands:
       ```
        terraform init
        terraform apply
       ```
2. Configure Cluster Access
`az aks get-credentials --resource-group <your-resource-group> --name <your-cluster-name>`
3. Deploy Applications (Helm)
   1.Ensure your Docker images for the backend and frontend are built and pushed to your ACR.
   2. For the database and helm-backend charts, create copies of the secrets.yaml.example files, name them secrets.yaml, and fill them with your credentials.
   3. Deploy the components:
   ```
    # Database
    helm install db-release ./database -f ./database/values.yaml -f ./database/secrets.yaml
    
    # Backend
    helm install backend-release ./helm-backend -f ./helm-backend/values.yaml -f ./helm-backend/secrets.yaml
    
    # Frontend
    helm install frontend-release ./helm-frontend
   ```
4. Deploy Ingress Controller & Access the Application
To expose our application to the internet, we use the NGINX Ingress Controller. It acts as a single entry point and an intelligent router for all traffic.
  1. Add the official Helm repository for Ingress-NGINX:
```helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx```
  2. Update your Helm chart repositories:
```helm repo update```
  3. Install the Ingress Controller into its own namespace, `ingress-basic`:
```helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-basic --create-namespace```
  4. Find the external IP address of your Ingress Controller. This is your website's public IP.
```
# Wait a minute or two until an IP address appears under EXTERNAL-IP
kubectl get service ingress-nginx-controller -n ingress-basic
```
5. Open this IP address in your web browser. You should see your frontend application. Requests to `/api/` will be automatically routed to the backend.

# 📊 Monitoring (Prometheus + Grafana)
To collect metrics and visualize the health of our cluster and applications, we use the kube-prometheus-stack. It includes Prometheus for data collection and Grafana for creating dashboards.

**Stack Installation**
1. Add the `prometheus-community` repository:
```helm repo add prometheus-community https://prometheus-community.github.io/helm-charts```
2. Update repositories:
```helm repo update```
3. Install the **kube-prometheus-stack** into a dedicated **monitoring** namespace:
```helm install monitoring prometheus-community/kube-prometheus-stack --namespace monitoring --create-namespace```
**Accessing Grafana**
The easiest way to access the Grafana dashboard is by forwarding a port from the cluster to your local machine.
1. Run the port-forward command in a separate terminal. It will remain active until you stop it (Ctrl+C).
```kubectl port-forward svc/monitoring-grafana 3000:80 -n monitoring```
Open Grafana in your browser by navigating to: **http://localhost:3000**
Log in using the default credentials:
  * Username: `admin`
  * Password: `prom-operator`
4. Browse the dashboards. For example, to see the status of your pods:
 * Click the Dashboards icon (four squares) on the left menu.
 * Find the "Kubernetes / Compute Resources / Pod" dashboard.
 * Select your namespace (default or smachno-app) in the filters at the top to see CPU and Memory usage graphs for your applications.
Now you can monitor the health of your application and infrastructure in real-time!

# 🔄 CI/CD Pipeline
This project is configured with two separate GitHub Actions workflows located in `.github/workflows/`:
`deploy-backend.yml`: Triggers on changes in the `backend/` directory.
`deploy-frontend.yml`: Triggers on changes in the `frontend/` directory.
Each pipeline performs the following steps:
1. **Login to Azure**: Authenticates using OIDC.
2. **Build & Push:** Builds a Docker image using az acr build and tags it with the unique commit SHA.
3. **Deploy to AKS:** Executes `helm upgrade --install`, passing in the new image tag to update the deployment in Kubernetes.

# 📂 Project Structure
.<br>
├── .github/workflows/      # GitHub Actions CI/CD pipelines<br>
│   ├── deploy-backend.yml <br>
│   └── deploy-frontend.yml <br>
├── backend/                # Django application source code <br>
├── frontend/               # React application source code <br>
├── database/               # Helm chart for PostgreSQL <br>
├── helm-backend/           # Helm chart for Django <br>
├── helm-frontend/          # Helm chart for React <br>
└── terraform/              # Terraform code for infrastructure<br> 

# 📈 Future Improvements
* HTTPS: Configure automatic SSL certificate generation using Cert-Manager and Let's Encrypt.
* Managed Database: Replace the StatefulSet with a managed Azure Database for PostgreSQL for better reliability and manageability.
* GitOps: Implement ArgoCD or Flux to synchronize the cluster state with the Git repository.
* Testing: Add automated testing stages (unit, integration) to the CI/CD pipelines.
* Alerting: Configure Alertmanager to send notifications (e.g., to Slack) when issues arise in the cluster.
