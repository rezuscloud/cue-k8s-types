// Package k8s provides shared Kubernetes type definitions for CUE manifest
// generation across RezusCloud IaC repositories (talos-iac, k8s-iac).
//
// Two layers:
//   - Primitives: building blocks (#Metadata, #Toleration, #EnvVar, etc.)
//   - Resources:  complete K8s resource shapes (#Namespace, #HTTPRoute, etc.)
//
// Consuming repos import this package and unify their config structs against
// these schemas for compile-time validation.  The primitives layer is used
// by infrastructure manifests (Cilium, CSI, Gateway API).  The resources
// layer is used by app manifests (namespace, PVC, configmap, httproute).
package shared

import "encoding/yaml"

// =============================================================================
// Primitives — building blocks for infrastructure manifests
// =============================================================================

// #Metadata is the standard object metadata structure.
#Metadata: {
	name:        string
	namespace:   string
	labels?:     {[string]: string}
	annotations?: {[string]: string}
}

// #PolicyRule defines an RBAC policy rule.
#PolicyRule: {
	apiGroups: [...string]
	resources: [...string]
	verbs:     [...string]
}

// #RoleRef references a Role or ClusterRole in an RBAC binding.
#RoleRef: {
	apiGroup: string
	kind:     string
	name:     string
}

// #Subject references a user, group, or service account in an RBAC binding.
#Subject: {
	kind:      string
	name:      string
	namespace: string
}

// #Toleration defines a pod toleration for scheduling.
#Toleration: {
	key?:      string
	operator:  string | *"Exists"
	value?:    string
	effect?:   string
	tolerationSeconds?: int
}

// #NodeSelectorRequirement defines a node selector requirement.
#NodeSelectorRequirement: {
	key:      string
	operator: string
	values?: [...string]
}

// #EnvVar defines a container environment variable.
#EnvVar: {
	name:  string
	value?: string
	valueFrom?: {
		fieldRef?: {
			apiVersion: string | *"v1"
			fieldPath:  string
		}
		secretKeyRef?: {
			name: string
			key:  string
		}
		configMapKeyRef?: {
			name: string
			key:  string
		}
	}
}

// #VolumeMount defines a container volume mount.
#VolumeMount: {
	name:      string
	mountPath: string
	subPath?:  string
	readOnly?: bool | *false
}

// #ContainerPort defines a container port.
#ContainerPort: {
	name?:          string
	containerPort:  int
	protocol:       string | *"TCP"
	hostPort?:      int
}

// #Probe defines a container probe (readiness, liveness, startup).
#Probe: {
	httpGet?: {
		path: string
		port: int | string
		httpHeaders?: [...{name: string, value: string}]
		scheme?: string
	}
	exec?: {
		command: [...string]
	}
	tcpSocket?: {
		port: int | string
	}
	initialDelaySeconds: int | *0
	periodSeconds:       int | *10
	timeoutSeconds:      int | *1
	successThreshold:    int | *1
	failureThreshold:    int | *3
}

// #ResourceRequirements defines compute resource requests and limits.
#ResourceRequirements: {
	requests?: {
		cpu?:    string
		memory?: string
		"ephemeral-storage"?: string
	}
	limits?: {
		cpu?:    string
		memory?: string
		"ephemeral-storage"?: string
	}
}

// =============================================================================
// Resources — complete Kubernetes resource shapes for app manifests
// =============================================================================

// #Namespace generates a validated Namespace resource.
#Namespace: {
	apiVersion: "v1"
	kind:       "Namespace"
	metadata: {
		name:   string
		labels: {[string]: string}
	}
}

// #HTTPRoute generates a validated Gateway API HTTPRoute resource.
#HTTPRoute: {
	apiVersion: "gateway.networking.k8s.io/v1"
	kind:       "HTTPRoute"
	metadata: {
		name:      string
		namespace: string
		labels:    {[string]: string}
	}
	spec: {
		parentRefs: [...{
			name:        string
			namespace:   string
			sectionName?: string
		}]
		hostnames: [...string]
		rules: [...{
			matches: [...{
				path: {
					type:  string | *"PathPrefix"
					value: string
				}
				headers?: [...{
					type:  string | *"Exact"
					name:  string
					value: string
				}]
			}]
			backendRefs: [...{
				name:  string
				port:  int
				weight?: int
			}]
		}]
	}
}

// #PVC generates a validated PersistentVolumeClaim resource.
#PVC: {
	apiVersion: "v1"
	kind:       "PersistentVolumeClaim"
	metadata: {
		name:      string
		namespace: string
		labels:    {[string]: string}
	}
	spec: {
		storageClassName: string
		accessModes: [...string]
		resources: {
			requests: {
				storage: string
			}
		}
		volumeMode?:  string | *"Filesystem"
		volumeName?:  string
		selector?: {
			matchLabels?:   {[string]: string}
			matchExpressions?: [...{
				key:      string
				operator: string
				values:   [...string]
			}]
		}
	}
}

// #ConfigMap generates a validated ConfigMap resource.
#ConfigMap: {
	apiVersion: "v1"
	kind:       "ConfigMap"
	metadata: {
		name:      string
		namespace: string
		labels:    {[string]: string}
	}
	data: {[string]: string}
}

// #Kustomization generates a validated Kustomize resource list.
#Kustomization: {
	apiVersion: "kustomize.config.k8s.io/v1beta1"
	kind:       "Kustomization"
	resources: [...string]
}

// #Secret generates a validated Secret resource.
#Secret: {
	apiVersion: "v1"
	kind:       "Secret"
	metadata: {
		name:      string
		namespace: string
		labels:    {[string]: string}
	}
	type:  string | *"Opaque"
	data?: {[string]: string}
	stringData?: {[string]: string}
}

// =============================================================================
// Utilities — shared helpers for manifest generation
// =============================================================================

// #GenerateYAMLDocs concatenates multiple structs into a multi-document YAML
// stream with `---` separators.
#GenerateYAMLDocs: {
	docs: [...]
	output: string
	if len(docs) == 1 {
		output: yaml.Marshal(docs[0])
	}
	if len(docs) > 1 {
		output: yaml.Marshal(docs[0]) + "\n---\n" + (#GenerateYAMLDocs & {docs: docs[1:]}).output
	}
}

// #GenerateYAML marshals a single struct to YAML.
#GenerateYAML: {
	doc:    _
	output: yaml.Marshal(doc)
}
