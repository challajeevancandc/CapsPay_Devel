#!/bin/bash

set -e

systemctl status tomcat

if [ $? -gt 0 ]; then
	exit 1
else 
	exit 0
fi 

rm -rf /opt/codedeploy-agent/deployment-root/*