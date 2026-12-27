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
### Install GNUstep Back
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS
DEBUG=${DEBUG:-NO}
MAKEFILES=$(gnustep-config --variable=GNUSTEP_MAKEFILES)
. ${MAKEFILES}/GNUstep.sh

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
sleep 2

clear
STR="Building and installing ${ITEM_NAME:2:12}"
subtitulo

### Modern build env
if [ -f "${SCRIPTS}/env_modern.sh" ] && [ -f "${SCRIPTS}/env_modern.sh" ];then
	. "${SCRIPTS}/env_modern.sh"
else
	alert "Script ${SCRIPTS}/env_modern.sh was not found."
	exit 1
fi

MAKEFILES=$(gnustep-config --variable=GNUSTEP_MAKEFILES)
. "${MAKEFILES}/GNUstep.sh"

pushd . >/dev/null
cd build/${REPO} || exit 1

printf "Configuring...\n"
./configure &>>$LOG &
PID=$!
spinner
printf "\rBuilding...\n"
make -j8 &>>$LOG &
PID=$!
spinner
printf "\rInstalling...\n"
### The command below was modified according to issue 925 of libs-gui
### and the comment by rfm
sudo LD_LIBRARY_PATH="$LD_LIBRARY_PATH" PATH="$PATH" -E make messages=yes install &>>$LOG &
PID=$!
spinner
ok "\rDone"

sudo ldconfig

popd >/dev/null
stop

sudo ldconfig

info "All was done for ${ITEM_NAME:2:12}."
sleep 2
stop
