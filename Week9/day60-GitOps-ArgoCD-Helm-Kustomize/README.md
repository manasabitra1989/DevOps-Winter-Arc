

# Day 60 — GitOps with Argo CD, Helm & Kustomize

> **DevOps Winter Arc — Day 60**  
> Focus: Declarative continuous delivery to Kubernetes using GitOps, Argo CD, Kustomize, and Helm.

## 1. Objective

The objective of this lab is to build a GitOps-ready Kubernetes configuration repository, customize manifests for development and production with Kustomize, define an Argo CD Application with automated synchronization and self-healing, and inspect Helm chart templating.

The lab uses local tools and a local Kubernetes cluster such as kind or Minikube. It does not require AWS EKS or cloud resources.

By the end of this lab, I can:

- Explain GitOps and the difference between push-based CI/CD and pull-based delivery.
- Store Kubernetes’ desired state as version-controlled YAML in Git.
- Use Kustomize bases and overlays to customize the same application for different environments.
- Configure an Argo CD Application to sync manifests from a Git repository.
- Explain automated sync, pruning, self-healing, and configuration drift.
- Create, lint, and render a Helm chart locally.
- Choose between Helm and Kustomize, or combine them where appropriate.

## 2. Topics to Learn

- GitOps principles: declarative desired state, version control, automated pull, and continuous reconciliation.
- Push-based CI/CD versus pull-based GitOps.
- Separation of application source code and GitOps configuration repositories.
- Kustomize bases, overlays, prefixes, and patches.
- Helm charts, `values.yaml`, Go templates, and local rendering.
- Argo CD architecture and the `Application` custom resource.
- Argo CD automated sync, `prune`, and `selfHeal`.
- Configuration drift and automatic reconciliation.
- Deployment strategies: rolling updates, blue/green, and canary releases.

## 3. Core Concepts

### 3.1 What is GitOps?

GitOps is an operating model for managing infrastructure and application deployments through Git. The desired state of a system is described declaratively in version-controlled files. A controller running in or near the cluster continuously compares that desired state with the actual state and reconciles differences.

For Kubernetes, the desired state may include Deployments, Services, replica counts, container images, and configuration.

The four core ideas are:

1. **Declarative desired state:** describe what should exist, rather than scripting every step to create it.
2. **Versioned and immutable history:** store desired configuration in Git so changes can be reviewed, traced, and reverted.
3. **Automated pull:** a controller retrieves the desired configuration from the repository.
4. **Continuous reconciliation:** the controller checks the actual cluster state and works to make it match the desired state.

Git becomes the source of truth for the configuration managed by GitOps.

### 3.2 Push-based CI/CD vs. pull-based GitOps

**Push-based CI/CD:** a pipeline runs commands against the target cluster, commonly using `kubectl` or deployment credentials. The pipeline pushes changes to the cluster.

**Pull-based GitOps:** a controller such as Argo CD runs in or alongside the cluster. It retrieves configuration from Git and applies the desired state. The CI pipeline can update Git without needing direct production-cluster credentials.

Pull-based delivery can reduce cluster exposure because build pipelines do not need broad credentials to access production Kubernetes. The controller is responsible for applying the approved configuration. Git review and access controls remain important.

### 3.3 Application repository vs. GitOps repository

An application repository usually contains source code, tests, Dockerfiles, and CI workflows.

A GitOps repository contains deployment configuration, such as Kubernetes manifests, Kustomize overlays, and Argo CD Application definitions.

A common workflow is:

1. A developer changes application code.
2. CI tests the code and builds a container image.
3. CI publishes the image to a registry.
4. A workflow updates the image tag in the GitOps repository.
5. Argo CD detects the Git change and reconciles the cluster.

Separating these repositories can make application development and deployment configuration independently reviewable. Small projects may keep both in one repository, but the logical responsibilities remain distinct.

### 3.4 What is Kustomize?

Kustomize customizes Kubernetes YAML without requiring a template language. It starts with reusable base manifests and applies environment-specific overlays.

- **Base:** common resources shared by environments.
- **Overlay:** environment-specific configuration layered over a base.
- **Patch:** changes selected fields in a resource.
- **`namePrefix`:** adds a prefix to generated resource names.
- **`kubectl kustomize`:** renders a Kustomize directory into plain Kubernetes YAML.

For this lab, the base defines one web application. The dev overlay keeps one replica and adds the `dev-` prefix. The prod overlay sets three replicas and adds the `prod-` prefix.

### 3.5 What is Helm?

Helm is a Kubernetes package manager. A Helm chart packages Kubernetes resource templates and configurable values.

Common chart files include:

- `Chart.yaml`: chart metadata and version.
- `values.yaml`: default configuration values.
- `templates/`: Kubernetes manifests written with Go template syntax.
- `charts/`: optional chart dependencies.

Helm renders templates using values. It can also manage releases in a Kubernetes cluster, including release revisions and history.

The command `helm template` renders a chart locally without installing it in a cluster.

### 3.6 What is Argo CD?

Argo CD is a declarative GitOps continuous-delivery controller for Kubernetes. An Argo CD `Application` describes:

- **Source:** the Git repository, revision, and path containing manifests.
- **Destination:** the Kubernetes cluster and namespace where resources should be applied.
- **Sync policy:** how Argo CD should apply and reconcile the desired state.

Argo CD compares the Git configuration with live cluster resources. It reports whether the application is `Synced` or `OutOfSync`, and whether its resources are `Healthy`, `Progressing`, or in another health state.

### 3.7 Automated sync, prune, and self-heal

The lab enables automated synchronization with:

```yaml
syncPolicy:
  automated:
    prune: true
    selfHeal: true
```

- **Automated sync:** Argo CD applies changes from the configured Git source without requiring a manual sync each time.
- **`prune: true`:** resources previously managed by the Application but removed from Git can be deleted from the cluster.
- **`selfHeal: true`:** if a managed live resource is manually changed away from the desired Git configuration, Argo CD attempts to restore the Git-defined state.

Pruning can delete resources. Review the repository and Application scope carefully before enabling it.

### 3.8 Configuration drift

Configuration drift occurs when the actual cluster state differs from the desired state stored in Git.

For example, Git declares one replica, but someone manually scales the Deployment to four replicas. With automated sync and self-healing enabled, Argo CD detects the difference and reconciles the Deployment back to one replica.

## 4. Practical Lab — Kustomize and Argo CD

### 4.1 Lab layout

The Day 60 folder contains the following structure:

```text
day60-GitOps-ArgoCD/
├── base/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── kustomization.yaml
├── overlays/
│   ├── dev/
│   │   ├── kustomization.yaml
│   │   └── replica-patch.yaml
│   └── prod/
│       ├── kustomization.yaml
│       └── replica-patch.yaml
└── argocd/
    └── application-dev.yaml
```

### 4.2 Create the base Deployment

File: `base/deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web-app
  template:
    metadata:
      labels:
        app: web-app
    spec:
      containers:
        - name: web
          image: nginx:1.27-alpine
          ports:
            - containerPort: 80
```

**Explanation:**

- `kind: Deployment` asks Kubernetes to manage the desired number of application Pods.
- `replicas: 1` declares one Pod as the desired count.
- The selector and Pod label both use `app: web-app`, so the Deployment can identify its Pods.
- The container uses the `nginx:1.27-alpine` image and listens on port 80.

### 4.3 Create the Service

File: `base/service.yaml`

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web-app
spec:
  selector:
    app: web-app
  ports:
    - port: 80
      targetPort: 80
```

**Explanation:**

The Service provides a stable network endpoint for Pods matching `app: web-app`. It exposes Service port 80 and forwards traffic to container port 80.

The Deployment and Service selectors must match the Pod labels.

### 4.4 Define the base Kustomization

File: `base/kustomization.yaml`

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
  - service.yaml
```

This file tells Kustomize which resources belong to the base. Kustomize can render both resources together.

### 4.5 Create the dev overlay

File: `overlays/dev/kustomization.yaml`

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namePrefix: dev-
resources:
  - ../../base
patches:
  - path: replica-patch.yaml
```

File: `overlays/dev/replica-patch.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
spec:
  replicas: 1
```

**Explanation:**

The dev overlay imports the base, adds the `dev-` prefix to resource names, and applies a patch to the Deployment replica count. The resulting Deployment is named `dev-web-app` and has one replica.

### 4.6 Create the prod overlay

File: `overlays/prod/kustomization.yaml`

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namePrefix: prod-
resources:
  - ../../base
patches:
  - path: replica-patch.yaml
```

File: `overlays/prod/replica-patch.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
spec:
  replicas: 3
```

**Explanation:**

The prod overlay uses the same base but applies a different replica count and name prefix. The resulting Deployment is named `prod-web-app` and has three replicas.

### 4.7 Render and inspect Kustomize output

Run these commands from the Day 60 folder:

```bash
kubectl kustomize overlays/dev
kubectl kustomize overlays/prod
```

The rendered dev configuration should contain `dev-web-app` with one replica. The rendered prod configuration should contain `prod-web-app` with three replicas.

To compare the dev configuration with the live cluster, when connected to the intended cluster:

```bash
kubectl diff -k overlays/dev
```

`kubectl diff` shows differences; it does not apply the configuration. It may return a non-zero status when differences exist, which is expected.

### 4.8 Commit and push the GitOps configuration

The Argo CD Application points to a Git repository. Commit and push the manifests before asking Argo CD to sync them.

Example commands:

```bash
git add base overlays argocd
git commit -m "Add Day 60 GitOps manifests"
git push origin main
```

Use the actual repository URL and branch configured for your project.

### 4.9 Create the Argo CD Application

File: `argocd/application-dev.yaml`

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: web-app-dev
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/rishipanchal1775/DevOps-Winter-Arc.git
    targetRevision: main
    path: Week9-Helm-Kustomize/day60-GitOps-ArgoCD/overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: dev
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

**Important fields:**

- `metadata.name`: the Argo CD Application name.
- `metadata.namespace`: the namespace where the Argo CD Application object lives.
- `source.repoURL`: Git repository containing the desired configuration.
- `source.targetRevision`: branch, tag, or commit to track.
- `source.path`: directory Argo CD renders. In this project, it is the dev overlay.
- `destination.namespace`: namespace where the application resources are deployed.
- `CreateNamespace=true`: allows Argo CD to create the destination namespace if it does not exist.

The `argocd` namespace is where the Argo CD Application object is stored. The `dev` namespace is where the web application resources are deployed.

### 4.10 Install Argo CD in a local kind cluster

This section is for a local cluster. Confirm the current Kubernetes context before installing anything:

```bash
kubectl config current-context
kubectl get nodes
```

Create the Argo CD namespace and apply the official installation manifest:

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

Wait for the main deployments to become ready:

```bash
kubectl -n argocd rollout status deployment/argocd-server --timeout=5m
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=5m
kubectl -n argocd get pods
```

The Argo CD server and repository server should become ready. The installation manifest may emit warnings or fail to create an optional CRD depending on the environment; check that the core components and the `applications.argoproj.io` CRD exist before proceeding.

```bash
kubectl get crd applications.argoproj.io
```

### 4.11 Apply the Application and verify sync

From the Day 60 folder:

```bash
kubectl apply -f argocd/application-dev.yaml
kubectl -n argocd get applications
kubectl -n argocd describe application web-app-dev
```

Inspect the application resources:

```bash
kubectl -n dev get deployment,service,pods
kubectl -n dev rollout status deployment/dev-web-app --timeout=2m
kubectl -n argocd get application web-app-dev
```

Expected result after the Deployment is ready:

```text
NAME          SYNC STATUS   HEALTH STATUS
web-app-dev   Synced        Healthy
```

`Synced` means the managed resources match the desired configuration Argo CD rendered from Git. `Healthy` means the resources have passed Argo CD’s health assessment.

### 4.12 Test Argo CD self-healing

The dev overlay declares one replica. Manually change the live Deployment to four replicas:

```bash
kubectl -n dev scale deployment/dev-web-app --replicas=4
```

Check the Deployment:

```bash
kubectl -n dev get deployment dev-web-app
```

Argo CD should detect that the live replica count differs from Git and reconcile it back to one. Check again:

```bash
kubectl -n dev get deployment dev-web-app
kubectl -n argocd get application web-app-dev
```

Expected final state:

- Deployment replica count returns to one.
- Argo CD reports `Synced`.
- Argo CD reports `Healthy`.

This demonstrates configuration drift detection and automated self-healing.

## 5. Helm — Local Chart Exercise

This exercise creates a temporary chart and renders it locally. It does not deploy the chart to Kubernetes.

### 5.1 Create a starter chart

```bash
helm create demo-chart
```

Helm creates a chart directory with starter templates, a `Chart.yaml`, and a `values.yaml`.

### 5.2 Lint the chart

```bash
helm lint demo-chart
```

`helm lint` checks the chart for common issues. A successful lint indicates that the chart passes the checks performed by Helm; it does not guarantee that an application will run correctly in a cluster.

### 5.3 Render the chart locally

```bash
helm template demo-release ./demo-chart --set replicaCount=2
```

**Explanation:**

- `helm template` renders the chart’s templates into Kubernetes YAML.
- `demo-release` is the release name used during rendering.
- `./demo-chart` is the chart directory.
- `--set replicaCount=2` overrides the chart’s default replica count for this render.

The rendered output should include a Deployment with two replicas. Because this is a local render, it does not create a Helm release or Kubernetes resources.

## 6. Helm vs. Kustomize

| Dimension | Helm | Kustomize |
|---|---|---|
| Approach | Packages Kubernetes resources using Go templates and values | Customizes existing YAML using bases and overlays |
| Configuration | Template expressions and values, commonly in `values.yaml` | Plain YAML patches, prefixes, and overlays |
| Best suited for | Reusable charts, distributing applications, and third-party stacks | Environment-specific customization of Kubernetes manifests |
| Packaging | Charts can be versioned and distributed | No chart packaging format |
| Release tracking | Helm tracks release revisions and history in the cluster | Kustomize itself is a manifest renderer; Git history tracks configuration changes |
| Rendering | `helm template` | `kubectl kustomize` |
| Typical use | Installing or distributing a reusable application chart | Maintaining dev, staging, and prod variants of manifests |

### When to choose Helm

Choose Helm when you need to package and distribute an application, expose many configurable values, reuse templates, or install a third-party chart.

### When to choose Kustomize

Choose Kustomize when you already have Kubernetes YAML and want straightforward environment-specific changes without introducing template syntax.

### Can Helm and Kustomize be used together?

Yes. A team can use Helm to package and template an application, then use Kustomize to apply environment-specific changes to rendered or supported chart resources. The team should choose a clear ownership model so that the same fields are not unexpectedly managed in two places.

## 7. Reference Architecture — GitOps with CI and a Container Registry

A common production flow is:

1. A developer pushes application code.
2. CI tests the code, builds a container image, and pushes it to a registry such as Amazon ECR.
3. CI updates the image tag in the GitOps repository.
4. Argo CD detects the Git change.
5. Argo CD renders the desired configuration and reconciles the Kubernetes cluster.

The CI pipeline does not need direct production-cluster credentials to update the desired state. Argo CD performs the cluster-side reconciliation.

## 8. Deployment Strategies Overview

### Rolling update

Kubernetes gradually replaces old Pods with new Pods. This is a common default for Deployments and can keep the application available during a controlled rollout.

### Blue/green deployment

Two environments are maintained: blue (current) and green (new). Traffic is switched to the new environment after validation. This can make rollback fast, but requires capacity to run both environments during the transition.

### Canary deployment

A small portion of traffic is sent to the new version first. The rollout is expanded if the canary performs well. Canary releases reduce the initial blast radius but require traffic routing and monitoring support.

## 9. Interview Questions and Answers

### 1. What is GitOps, and what are its four core principles?

GitOps manages systems through declarative configuration stored in Git. Its core principles are declarative desired state, versioned configuration, automated pull of desired state, and continuous reconciliation between desired and actual state.

### 2. How does push-based CI/CD differ from pull-based GitOps?

In push-based CI/CD, the pipeline applies changes directly to the cluster. In pull-based GitOps, a cluster-side controller retrieves configuration from Git and applies it. Pull-based delivery can reduce the need for CI systems to hold direct production-cluster credentials.

### 3. How does Argo CD detect and resolve configuration drift?

Argo CD compares the live resources with the desired manifests from the configured Git revision. If they differ, the Application can become `OutOfSync`. With automated sync and self-healing enabled, Argo CD attempts to restore the desired state.

### 4. What is the difference between `prune: true` and `selfHeal: true`?

`prune: true` allows Argo CD to delete managed resources that have been removed from the desired configuration. `selfHeal: true` allows Argo CD to correct manual changes to live resources that differ from Git.

### 5. When should you choose Helm over Kustomize, and vice versa?

Choose Helm for reusable, configurable, distributable charts and release management. Choose Kustomize for simple customization of existing YAML across environments without template syntax.

### 6. Why separate the application source repository from the GitOps repository?

It separates application development from deployment configuration, allows each to have its own review and access controls, and lets CI publish an image and update the desired deployment version without directly deploying to the cluster.

### 7. How do you safely promote a release from dev to staging to prod?

Build and test an immutable image, update the dev configuration to the new image tag, validate it, then promote the same image tag through staging and production using reviewed Git changes. Keep environment-specific configuration separate and use approvals and monitoring appropriate to the environment.

### 8. Compare rolling, blue/green, and canary deployment strategies.

Rolling updates gradually replace old instances with new ones. Blue/green runs two environments and switches traffic after validation. Canary sends a small amount of traffic to the new version before expanding. They differ in traffic control, resource requirements, rollout speed, and rollback approach.

### 9. What is the role of a Kustomize base and overlay?

The base contains common Kubernetes resources. An overlay imports the base and applies environment-specific changes such as replica counts, names, labels, or patches.

### 10. What does `helm template` do?

It renders Helm chart templates into Kubernetes YAML locally using the chart’s values and any provided overrides. It does not install resources in the cluster.

### 11. What does `CreateNamespace=true` do in an Argo CD Application?

It tells Argo CD to create the destination namespace if it does not already exist.

### 12. Why should secrets not be committed as plain text to Git?

Anyone with access to the repository could read them, and Git history can retain them even after a file is removed. Use an appropriate secret-management approach and avoid committing passwords, tokens, or unencrypted Kubernetes Secret data.

## 10. Cleanup

Delete the Argo CD Application first:

```bash
kubectl delete -f argocd/application-dev.yaml
```

The Application has automated pruning enabled, so deleting the Application may also remove resources it manages. The lab’s dev namespace can then be removed:

```bash
kubectl delete namespace dev
```

If Argo CD was installed only for this exercise and should be removed from the local cluster:

```bash
kubectl delete namespace argocd
```

The Argo CD server runs inside Kubernetes, in a namespace. The Argo CD CLI is a separate client tool that can be installed on Ubuntu; installing the CLI alone does not run the Argo CD server.

Remove the temporary Helm chart after the exercise if it is no longer needed:

```bash
rm -rf demo-chart
```

Do not remove the Day 60 `base/`, `overlays/`, or `argocd/` project manifests if you want to retain the lab configuration.

## 11. Key Takeaways

- Git stores the desired state; the cluster is continuously reconciled toward it.
- Kustomize provides template-free customization of Kubernetes YAML with bases and overlays.
- Helm packages and templates reusable Kubernetes applications.
- Argo CD pulls configuration from Git and reconciles Kubernetes resources.
- Automated sync applies Git changes, pruning removes resources deleted from Git, and self-healing corrects live drift.
- Pull-based GitOps can reduce direct cluster access required by CI pipelines.
- Local labs can demonstrate GitOps concepts without using a cloud cluster or incurring cloud charges.

**Declare it. Sync it. Heal it.**

