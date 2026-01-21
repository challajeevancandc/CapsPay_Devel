#!/bin/sh
# setenv.sh - Set Tomcat execution options
#
export JAVA_OPTS="-Xms2048m -Xmx2048m newrelicAgentSetupValue"
JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
export LD_LIBRARY_PATH=/opt/tomcat/lib

export AWS_ACCESS_KEY_ID=awsAccessKey
export AWS_SECRET_KEY=awsSecretKey
