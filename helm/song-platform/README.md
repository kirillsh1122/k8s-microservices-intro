# Song Platform – Helm Chart Prerequisites

This Helm chart deploys the Song Platform microservices and their supporting Kubernetes resources.

Before installing the chart, ensure that the Kubernetes cluster meets the following requirements.

## 1. Kubernetes Environment

The chart is designed to run in a **K3s cluster** with the following topology:

| Node | Role | Hostname |
|---|---|---|
| Master | Control plane | `k3s-master` |
| Worker 1 | Worker | `k3s-worker-1` |
| Worker 2 | Worker | `k3s-worker-2` |

All three nodes must be operational and accessible within the cluster.

## 2. Local Path Provisioner

The cluster must have the Rancher Local Path Provisioner installed and running.

Required StorageClass provisioner:

```yaml
provisioner: rancher.io/local-path
```

The Local Path Provisioner is normally installed by default as part of a standard K3s setup.

Verify its availability:

```bash
kubectl get storageclass
kubectl get pods -n kube-system | grep local-path
```

## 3. Local Path Provisioner Configuration

The Local Path Provisioner configuration must be updated to provide dedicated storage directories on both worker nodes.

The configuration is maintained in the `local-path-config` ConfigMap in the `kube-system` namespace.

Update the `config.json` entry with the following configuration:

```json
{
  "nodePathMap": [
    {
      "node": "DEFAULT_PATH_FOR_NON_LISTED_NODES",
      "paths": [
        "/var/lib/rancher/k3s/storage"
      ]
    },
    {
      "node": "k3s-worker-1",
      "paths": [
        "/data/db-data"
      ]
    },
    {
      "node": "k3s-worker-2",
      "paths": [
        "/data/db-data"
      ]
    }
  ]
}
```

Apply the configuration using:

```bash
kubectl edit configmap local-path-config -n kube-system
```

Alternatively, update the ConfigMap declaratively using a Kubernetes manifest.

### Storage Directory Requirements

The following directories must exist on both worker nodes:

| Node | Required directory |
|---|---|
| `k3s-worker-1` | `/data/db-data` |
| `k3s-worker-2` | `/data/db-data` |

Create the directories on each worker:

```bash
sudo mkdir -p /data/db-data
```

Ensure that the directories have appropriate permissions for the Local Path Provisioner and the workloads using them.

### Verify the configuration

```bash
kubectl get configmap local-path-config -n kube-system -o yaml
```

If the Local Path Provisioner does not automatically reload its configuration, restart its deployment or pods according to your K3s installation.

## 4. StorageClass Requirements

The chart uses the following provisioner:

- `rancher.io/local-path`

Make sure that the provisioner is available before installing the chart.

**Important:** StorageClasses and PersistentVolumes are cluster-scoped resources. Ensure that resources with the same names are not already managed by another Helm release or installed independently with conflicting ownership.

## 5. Cluster Readiness Checklist

Before installing the chart, verify the following:

- [ ] K3s master node `k3s-master` is operational.
- [ ] Worker nodes `k3s-worker-1` and `k3s-worker-2` are operational.
- [ ] All nodes are in the `Ready` state.
- [ ] Rancher Local Path Provisioner is installed and running.
- [ ] `local-path-config` contains the expected `nodePathMap`.
- [ ] `/data/db-data` exists on both worker nodes.
- [ ] The Kubernetes user has sufficient permissions to create namespaces and the chart's resources.

Verify node readiness:

```bash
kubectl get nodes -o wide
```

Once all prerequisites are satisfied, the cluster is ready for the Song Platform Helm chart installation.
