IP=$(terraform output -raw instance_private_ip)
echo "$IP ansible_user=ubuntu" | sudo tee -a /etc/ansible/hosts