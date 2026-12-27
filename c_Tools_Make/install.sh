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
### Install GNUstep Tools Make
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS
DEBUG=${DEBUG:-NO}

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

STR="Checking Libobjc"
subtitulo

printf "We avoid to rely on different runtimes..."

ls -l /usr/local/lib/libobjc.so.4.6 2>/dev/null
if [ $? -eq 0 ];then
	dpkg -S /usr/local/lib/libobjc.so.4.6 2>/dev/null
	if [ $? -ne 0 ];then
		echo "Libobjc found and not owned by a Debian package: I guess a leftover of a previous installation of the Modern Runtime."
		sudo mv --verbose /usr/local/lib/libobjc.so.4.6 /tmp/
		if [ -L /usr/local/lib/libobjc.so ];then
            /sudo unlink /usr/local/lib/libobjc.so
        fi
		sudo ldconfig
       echo "Cleaned."
	fi
fi
ok "Done. The context is clean now."

STR="Purge of previous GNUstep system";
subtitulo

dialog --backtitle "GNUstep Tools Make" --title "GNUstep System Deletion" \
 --yesno "Because the whole GNUstep system will be erased and then rebuilt, \
you shall rebuild also all the stuff: frameworks, core apps...\n  \nDo you confirm previous GNUstep system deletion?"  12 60

if [ $? -eq 0 ];then
    clear;echo "You chose Yes..."
    if [ -d /usr/GNUstep ];then
        pushd . >/dev/null
	    cd /usr
	    sudo rm -fR GNUstep
        popd >/dev/null
        ok "Done"
        stop
        sleep 2
    fi
else
    clear;echo "You aborted..."
    exit
fi

clear
STR="Configuring and installing ${ITEM_NAME:2:12}"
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

printf "Configuring...\n"
# LAYOUT was set by INFO.ini
if [ "$DEBUG" == "YES" ];then
	./configure --with-layout=${LAYOUT} \
	--enable-native-objc-exceptions \
  	--enable-objc-arc \
  	--with-runtime-abi=gnustep-2.2 \
  	--with-library-combo=ng-gnu-gnu \
  	CC="clang" CXX="clang++" CPP="clang -E" LDFLAGS="-fuse-ld=lld"
	ok "Done"
else
	./configure --with-layout=${LAYOUT} \
	--enable-native-objc-exceptions \
  	--enable-objc-arc \
  	--with-runtime-abi=gnustep-2.2 \
  	--with-library-combo=ng-gnu-gnu \
  	CC="clang" CXX="clang++" CPP="clang -E" LDFLAGS="-fuse-ld=lld" &>>$LOG &
	PID=$!
	spinner
	ok "\rDone"
fi

printf "\rBuilding...\n"
if [ "$DEBUG" == "YES" ];then
	make -j8
	ok "Done"
else
	make -j8 &>>$LOG &
	PID=$!
	spinner
	ok "\rDone"
fi

printf "Installing...\n"
if [ "$DEBUG" == "YES" ];then
	sudo LD_LIBRARY_PATH="$LD_LIBRARY_PATH" PATH="$PATH" -E make messages=yes install
	ok "Done"
else
	sudo LD_LIBRARY_PATH="$LD_LIBRARY_PATH" PATH="$PATH" \
	-E make messages=yes install &>>$LOG &
	PID=$!
	spinner
	ok "\rDone"
fi


popd >/dev/null
stop

sudo ldconfig

info "All was done for ${ITEM_NAME}."
sleep 2
stop
