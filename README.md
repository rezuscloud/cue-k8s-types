# cue-k8s-types

Shared CUE type definitions for Kubernetes manifests across RezusCloud IaC repositories.

## Usage

This package is consumed as a **git submodule** in both `talos-iac` and `k8s-iac`:

```
manifest/
├── shared/      # git submodule → rezuscloud/cue-k8s-types
│   └── k8s.cue  # shared types
├── defs/        # repo-specific extensions (talos-iac only)
├── cue.mod/
└── ...
```

Import in CUE files:

```cue
// talos-iac (module: rezus.cloud/manifests)
import k8s "rezus.cloud/manifests/shared"

// k8s-iac (module: rezus.cloud/k8s-manifests)
import k8s "rezus.cloud/k8s-manifests/shared"
```

## Two Layers

| Layer | Types | Used by |
|-------|-------|---------|
| **Primitives** | `#Metadata`, `#Toleration`, `#EnvVar`, `#VolumeMount`, `#Probe`, `#ResourceRequirements` | Infrastructure manifests (Cilium, CSI, Gateway API) |
| **Resources** | `#Namespace`, `#HTTPRoute`, `#PVC`, `#ConfigMap`, `#Secret`, `#Kustomization` | App manifests (namespace, PVC, configmap, httproute) |
| **Utilities** | `#GenerateYAMLDocs`, `#GenerateYAML` | Multi-document YAML generation |

## Versioning

Bump types here when Kubernetes APIs change. CI in both consuming repos validates that committed YAML matches CUE output.
