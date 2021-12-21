#!/bin/bash

set -e

systemctl start tomcat

systemctl restart httpd
