#!/bin/bash
pub_key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINCUKSBSc+jlCPaUWdJiUP7pf2dxyINoiRO9lcvNkzKe ubuntu@ip-172-31-2-234"
mkdir -p /home/ubuntu/.ssh
echo "$pub_key" >> /home/ubuntu/.ssh/authorized_keys
chown -R ubuntu:ubuntu /home/ubuntu/.ssh
chmod 700 /home/ubuntu/.ssh
chmod 600 /home/ubuntu/.ssh/authorized_keys