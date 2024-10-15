#!/bin/sh
# symmetry.sh - Set Symmetry Upgrade
#
[ -f "/opt/symmetry/ste.zip" ] && sudo unzip -o /opt/symmetry/ste.zip -d /opt/
sudo cp -f -r /opt/symmetry/ste.conf /opt/ste/ste-root/
sudo chmod +x /opt/ste/ste-root/ste.conf
sudo cp /opt/ste/ste-interface-files/java/*.jar /opt/tomcat/lib/
sudo cp /opt/ste/ste-shared-libraries/*.so /opt/tomcat/lib/
sudo cp /opt/ste/ste-shared-libraries/*.so /usr/local/lib/
sudo /sbin/ldconfig
