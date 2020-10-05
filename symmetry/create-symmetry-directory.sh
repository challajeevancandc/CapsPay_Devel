#!/bin/bash

#check directory exists or not then create
directory=/opt/symmetry/
if [ -d "$directory" ];
then
	echo "===================$directory exists==================="	
else 
	echo "===================creating symmetry directory==================="
	sudo mkdir /opt/symmetry/
	echo "===================created symmetry directory==================="
	echo "===================Permission access for symmetry directory==================="
	sudo chgrp -R deploy /opt/symmetry/
	sudo chmod -R 0774 /opt/symmetry/
fi
