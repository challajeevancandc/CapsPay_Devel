#!/bin/bash

#check backup zip file exits then delete
file=/opt/ste_backup.zip
if [ -f "$file" ];
then
	echo "$file exists"
	#unzip ste file 
	echo "===================extracting ste backup zip file to /opt/ from revert"
	sudo unzip -o /opt/ste_backup.zip -d /opt/
	echo "===================unzipped ste backup file to /opt/==================="

	#copy jar files to /opt/tomcat/lib
	echo "===================copying jar file to /tomcat/lib/==================="
	sudo cp /opt/ste/ste-interface-files/java/*.jar /opt/tomcat/lib/

	#copy .so library files to /opt/tomcat/lib and /usr/local/lib/ directory
	echo "===================copying library file to /tomcat/lib/==================="
	sudo cp /opt/ste/ste-shared-libraries/*.so /opt/tomcat/lib/
	echo "===================copying library file to /usr/local/lib/==================="
	sudo cp /opt/ste/ste-shared-libraries/*.so /usr/local/lib/
else
	echo "$file not exists"
fi

#Recaching the library files
echo "===================Recaching library files==================="
sudo /sbin/ldconfig
