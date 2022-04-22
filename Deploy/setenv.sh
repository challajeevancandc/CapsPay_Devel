#!/bin/sh
# setenv.sh - Set Tomcat execution options
#
export JAVA_OPTS="-Xms2048m -Xmx2048m -javaagent:/opt/newrelic/newrelic.jar"
JAVA_HOME=/usr/java/latest
export LD_LIBRARY_PATH=/opt/tomcat/lib

export AWS_ACCESS_KEY_ID=awsAccessKey
export AWS_SECRET_KEY=awsSecretKey
