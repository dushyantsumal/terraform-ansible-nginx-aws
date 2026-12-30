# AWS EC2 Provisioning & Nginx Deployment with Terraform and Ansible

This project automates provisioning an AWS EC2 instance (`t3.micro`) using Terraform, dynamically updating the Ansible inventory via a Bash script (`update_hosts.sh`), and configuring an Nginx web server with a custom HTML page using Ansible.

## Workflow Overview
1. **Terraform** creates the AWS EC2 instance (`main_ec2`), security group, and outputs `instance_private_ip` and `instance_public_ip`.
2. **Bash Script (`update_hosts.sh`)** reads `instance_private_ip` from Terraform output and safely appends it to `/etc/ansible/hosts` under the `[server]` group without deleting existing entries.
3. **Ansible (`playbook1.yml`)** connects over SSH, installs Nginx, deploys `index.html` to `/var/www/html/index.html`, and restarts the service.

## Repository Structure
| File | Description |
| :--- | :--- |
| `provider.tf` | Configures the AWS provider and target region. |
| `main.tf` | Defines the EC2 instance (`main_ec2`, `t3.micro`), security group, and key pair reference (`key_name`). |
| `output.tf` | Exports `instance_private_ip` and `instance_public_ip`. |
| `update_hosts.sh` | Reads `instance_private_ip` from Terraform output and appends `<ip> ansible_user=ubuntu` to `/etc/ansible/hosts`. |
| `playbook1.yml` | Installs Nginx, copies `index.html`, and restarts the Nginx service. |
| `index.html` | Custom static HTML page served by Nginx. |
| `key.sh` / `bash.sh` | Helper/bootstrap scripts used during setup. |
| `.terraform.lock.hcl` | Locks provider versions for consistent Terraform runs. |
| `.gitignore` | Excludes `.terraform/`, `terraform.tfstate`, `terraform.tfstate.backup`, and `*.pem` files from Git. |

## Prerequisites
- An AWS account with appropriate IAM permissions to create EC2 instances and security groups.
- **Terraform** and **Ansible** installed on the control node (Ubuntu EC2 master).
- An existing AWS EC2 Key Pair in the target region, referenced by `key_name` in `main.tf`.
- SSH connectivity allowed on port `22` (and HTTP on port `80` for Nginx) in the Security Group.

## Step-by-Step Execution

### Step 1: Provision EC2 with Terraform
Navigate to the project directory and launch the infrastructure:
```bash
cd ~/terrans
terraform init
terraform apply -auto-approve
terraform output
```
Verify that `instance_private_ip` and `instance_public_ip` are printed.

### Step 2: Update the Ansible Inventory (Bash Script)
Run `update_hosts.sh` from inside `~/terrans`:
```bash
chmod +x update_hosts.sh
./update_hosts.sh
cat /etc/ansible/hosts
```
This safely appends `<instance_private_ip> ansible_user=ubuntu` to `/etc/ansible/hosts` using `tee -a` so existing inventory lines are preserved. Make sure the `[server]` group header already exists in `/etc/ansible/hosts`.

### Step 3: Verify Connectivity & Run the Ansible Playbook
Test SSH/Ansible connectivity:
```bash
ansible server -m ping
```
*(Or ping a specific IP directly: `ansible <instance_private_ip> -m ping`)*

Deploy Nginx and the custom webpage:
```bash
ansible-playbook playbook1.yml
```
Once complete, open `http://<instance_public_ip>` in a browser to view the deployed `index.html` page.

### Step 4: Destroy Resources (Cleanup)
When finished, remove the AWS resources to avoid unnecessary charges:
```bash
terraform destroy -auto-approve
```

## Security & Best Practices
- **Do not commit sensitive or state files:** Keep `.terraform/`, `terraform.tfstate`, `terraform.tfstate.backup`, and `*.pem` keys ignored via `.gitignore`.
- **No hardcoded credentials:** Manage AWS credentials via IAM roles, environment variables, or AWS CLI profiles rather than inside `provider.tf`.
- **Key Pair handling:** Terraform only needs the existing AWS `key_name` in the same region to launch the instance; do not commit private `.pem` files to GitHub.

## Common Troubleshooting
- **`Warning: No outputs found`:** Run `terraform output` and `./update_hosts.sh` from inside `~/terrans`, where `terraform.tfstate` is located.
- **`Host key verification failed`:** SSH into the new worker once (`ssh ubuntu@<ip>`) and accept the fingerprint with `yes`, or set `host_key_checking = False` under `[defaults]` in `/etc/ansible/ansible.cfg` for lab environments.
- **Unreachable host on ping:** Confirm port `22` is open in the Security Group and that the IP in `/etc/ansible/hosts` matches the latest `terraform output`.
- **VS Code `Ansible-lint is not available`:** Install it via `sudo apt update && sudo apt install -y ansible-lint`, or disable `ansible.validation.lint` in VS Code Settings.