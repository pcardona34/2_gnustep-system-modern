#!/bin/bash

####################################################
### AGNoStep Desktop Wizard
### (c) 2026 Patrick Cardona
###
### Thanks for the GNUstep Developers Community
### This is Free and Open Source software.
### Read License in the root directory.
####################################################

################################
### Install libdispatch
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS

if [ ! -d ${SCRIPTS} ];then
    echo -e "Bad path: main SCRIPTS folder was not found.\n"
    exit 1
fi

################################
### You must be superuser to install
sudo -v

### Build and Install the GNUstep Item
clear

echo -e "\nDebug status: $DEBUG"
sleep 1

clear
STR="Building and installing ${ITEM_NAME:2:13}"
subtitulo

### Modern build env
if [ -f "${SCRIPTS}/env_modern.sh" ] && [ -f "${SCRIPTS}/env_modern.sh" ];then
	. "${SCRIPTS}/env_modern.sh"
else
	alert "Script ${SCRIPTS}/env_modern.sh was not found."
	exit 1
fi

pushd . >/dev/null
cd build/${REPO} || exit 1

if [ -d build ];then
    rm -fR build
fi
cmake -S . -B build \
  -G "Unix Makefiles" \
  -DCMAKE_C_COMPILER=clang \
  -DCMAKE_CXX_COMPILER=clang++

cmake --build build -j"$(nproc)"
sudo cmake --install build
sudo ldconfig
ok "Done"

popd >/dev/null
stop

ok "All was done for ${ITEM_NAME:2:13}"
sleep 2
stop
