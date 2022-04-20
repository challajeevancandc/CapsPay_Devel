#!/bin/bash

set -e

#cd /tmp/ansible
#./cups-files.sh
#sleep 5
#/opt/ansible/bin/ansible-playbook playbooks/cups-config.yml

systemctl start tomcat

systemctl restart httpd

rm -f /opt/tomcat/webapps/CapsPay/WEB-INF/lib/log4j-1.2.17.jar

#
