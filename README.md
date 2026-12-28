# Azure migration landing zone

A small hub-spoke network in Terraform, built as the target for migrating virtual machines to Azure.

```mermaid
flowchart LR
  subgraph hub["Hub 10.0.0.0/16"]
    mgmt["management 10.0.1.0/24"]
  end
  subgraph spoke["Workload spoke 10.1.0.0/16"]
    app["app 10.1.1.0/24 - Linux VM"]
    bastion["Bastion Developer"]
    data["data 10.1.2.0/24"]
  end

  subgraph shared["Shared spoke 10.2.0.0/16"]
    tools["tools 10.2.1.0/24"]
  end
  hub <-->|peering| spoke
  hub <-->|peering| shared
  bastion -->|SSH| app
```

## Design

- The hub holds shared management. Each workload gets its own spoke.
- Every subnet has its own network security group. Spokes accept SSH only from the hub management subnet and Bastion.
- The VM has no public IP and no password login. Admins connect through Bastion with an SSH key.
- Bastion uses the free Developer tier, which can't cross peerings, so it sits in the workload spoke. In production, one paid Bastion in the hub would serve all spokes.
- Subnets have no default outbound internet access.
- There is no Azure Firewall or VPN Gateway, because both bill by the hour even when idle.

## Check it without an Azure account

```sh
terraform init
terraform validate
terraform test
```

The tests use a mocked provider, so nothing is created.

## Deploy

```sh
az login
export ARM_SUBSCRIPTION_ID="<subscription id>"
terraform plan -out main.tfplan
terraform apply main.tfplan
terraform destroy
```

In PowerShell, set the variable with `$env:ARM_SUBSCRIPTION_ID = "<subscription id>"`.
The VM accepts the SSH key in `admin.pub`. Replace it with your own public key before you deploy.

## Deployed

Deployed to Azure on 28 December 2026, then destroyed to avoid cost.

![Resources in the Azure portal](docs/azure-resources.png)

Logged in to the VM through Bastion. The request to the internet times out, as designed:

![Bastion session on the VM](docs/bastion-login.png)

## Roadmap

- [x] Hub-spoke network, security groups, tests and CI
- [x] Virtual machines and secure access 
- [ ] Backup, monitoring and alerts
- [ ] Remote state and deployment from GitHub Actions with OIDC
