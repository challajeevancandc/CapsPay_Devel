#!/bin/bash

set -e

systemctl start tomcat

systemctl restart httpd

cd /tmp/ansible
./ansible-playbook playbooks/cups-config.yml