#!/bin/bash
#Copy ste zip file from share path or git repo to /home/deploy/ directory
#backup existing ste 
echo "===================started backup of ste directory to zip file==================="
sudo zip -r /opt/ste_backup.zip /opt/ste/
echo "===================backup completed==================="

#check zip file exits then delete
file=/opt/symmetry/ste.zip
if [ -f "$file" ];
then
	echo "$file exists"	
	#unzip ste file 
	echo "===================extracting ste zip file to /opt/"
	sudo unzip -o /opt/symmetry/ste.zip -d /opt/
	echo "===================unzipped ste file to /opt/==================="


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
