#!/bin/bash

set -e

#cd /tmp/ansible
#./cups-files.sh
#sleep 5
#/opt/ansible/bin/ansible-playbook playbooks/cups-config.yml

systemctl start tomcat

systemctl restart httpd


#
