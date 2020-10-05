#!/bin/bash

#check directory exists or not then create
[ ! -d "/opt/symmetry/" ] && sudo mkdir /opt/symmetry/;sudo chgrp -R deploy /opt/symmetry/;sudo chmod -R 0774 /opt/symmetry/;
