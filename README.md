# Azure migration landing zone

A small hub-spoke network in Terraform, built as the target for migrating virtual machines to Azure.

```mermaid
flowchart LR
  subgraph hub["Hub 10.0.0.0/16"]
    mgmt["management 10.0.1.0/24"]
  end
  subgraph spoke["Workload spoke 10.1.0.0/16"]
    app["app 10.1.1.0/24"]
    data["data 10.1.2.0/24"]
  end

  subgraph shared["Shared spoke 10.2.0.0/16"]
    tools["tools 10.2.1.0/24"]
  end
  hub <-->|peering| spoke
  hub <-->|peering| shared
```

## Design

- The hub holds shared management. Each workload gets its own spoke.
- Every subnet has its own network security group. Spokes accept SSH only from the hub management subnet.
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

## Roadmap

- [x] Hub-spoke network, security groups, tests and CI
- [ ] Virtual machines and secure access
- [ ] Backup, monitoring and alerts
- [ ] Remote state and deployment from GitHub Actions with OIDC
