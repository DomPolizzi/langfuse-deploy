# Deploy langfuse on EKS

## Prerequisites

1. Kubectl
2. Ansible
3. Vault
4. AWS account with permissions to deploy to the EKS cluster

## Getting Started

1. [make sure Kubectl is installed](https://kubernetes.io/docs/tasks/tools/install-kubectl-macos/)
2. [make sure Ansible is installed](https://formulae.brew.sh/formula/ansible)
3. Make sure you have permissions to fetch langfuse secrets in vault.
4. [make sure AWS CLI is installed](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
5. Add a new profile using AWS SSO to your AWS CLI (Can be skipped if you already have an account with correct permissions)

``` sh
aws configure sso
```

6. Authenticate AWS CLI for the current session, replacing offsecgpt-dev with the correct profile as appropriate.

``` sh
aws sso login --profile offsecgpt-dev
```

7. Make sure your kubeconfig (ussually in ~/.kube/config) gets populated with the cluster authentication parameters.

``` sh
aws eks update-kubeconfig --region us-east-1 --name eks-prod01-use1
```

8. Run the following:

``` sh
cd langfuse
ansible-playbook langfuse-deployment.yaml
```

# Upgrade langfuse on EKS

## Prerequisites

1. Helm
2. Ansible

## Getting Started

1. [make sure Helm is installed](https://helm.sh/docs/intro/install/)
2. Add the langfuse Helm repo

```sh
helm repo add langfuse https://langfuse.github.io/langfuse-k8s
```

3. [make sure Ansible is installed](https://formulae.brew.sh/formula/ansible)


4. Go into the `langfuse` directory and generate the langfuse configuration (values file).

```sh
cd langfuse
ansible-playbook generate_langfuse_helm.yaml -e "import_vault_secrets_token=VAULT_TOKEN" # results in a langfuse_config.yaml file in the cd
```

5. Update all your helm repositories.

```sh
helm repo update
```

6. Upgrade langfuse to version x.y

```sh
helm upgrade langfuse langfuse/langfuse --version x.y --values langfuse_config.yaml
```

---

## IMPORTANT: 

As of the creation of this readme there is a missing piece in the helm templates created by Langfuse. The service template (charts/langfuse/templates/web/service.yaml) does not include the option to rename the port to "https". We do use this portname in the service annotation in the service annotations in the langfuse_config.yaml. To get this working we currently have to pull their code and modify the portname in charts/langfuse/templates/web/service.yaml. 

To do this:

1. Pull the code:
``` bash
helm pull langfuse/langfuse --untar --untardir ./tmp
```

2. Make changes to `tmp/langfuse/templates/web/services.yaml`
``` yaml
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: https # <-- we require this field to be https instead of http
      nodePort: {{ .Values.service.nodePort }}
```

3. Test deployment, with a dry run:
``` bash
helm upgrade langfuse ./tmp/langfuse \
  -n langfuse \
  -f langfuse_config.yaml \
  --dry-run --debug
```

---

7. Verify the upgrade was succesfull in kubernetes, make sure all the pods are in a running state. 

```sh
kubectl get pods -n langfuse
```

8. Troubleshooting (Optional, when upgrade fails)

```sh
kubectl describe pod pod-id -n langfuse

kubectl describe deployment deployment-id -n langfuse

kubectl describe statefulsets sts-id -n langfuse

kubectl describe nodes node-id -n langfuse

kubectl describe pvc pvc-id -n langfuse

kubectl describe pv pv-id -n langfuse
```