#!/bin/sh
# setenv.sh - Set Tomcat execution options
#
#export JAVA_OPTS="-Xms2048m -Xmx2048m newrelicAgentSetupValue"
#JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
#export LD_LIBRARY_PATH=/opt/tomcat/lib

export JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
export PATH=$JAVA_HOME/bin:$PATH

# ---- Crystal native libraries ----
export CRYSTAL_HOME=/opt/crystal
export LD_LIBRARY_PATH=$CRYSTAL_HOME/lib:/opt/tomcat/lib:/usr/lib:/usr/lib64

export JAVA_OPTS="
 -Xms2048m
 -Xmx2048m
 -Djava.awt.headless=true
 -Dsun.java2d.xrender=false
 -Dsun.java2d.opengl=false
 -Dsun.java2d.fontpath=/usr/share/fonts
 newrelicAgentSetupValue
"

export AWS_ACCESS_KEY_ID=awsAccessKey
export AWS_SECRET_KEY=awsSecretKey
