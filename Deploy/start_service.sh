#!/bin/bash

set -e

cd /tmp/ansible
./cups-files.sh
sleep 5
./ansible-playbook playbooks/cups-config.yml

systemctl start tomcat

systemctl restart httpd

#
