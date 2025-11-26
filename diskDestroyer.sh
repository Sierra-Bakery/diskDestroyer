#!/bin/bash
# diskDestroyer - SHELL
# - Automatically removes any and all data from a disk by replacing with zeros using dd
# - - USE WITH CAUTION - -

clear
ver=0.0.0.15363
loop=1
targetdir=""
targetname=""
targetprev=""
targetnow=""

getTarget() {
    while true; do
        refreshList
        targetdir=$(ls /dev/sd? 2>/dev/null | head -n 1)

        if [[ -n "$targetdir" ]]; then
            targetname=$(basename "$targetdir")
            break
        fi

        sleep 1
    done
}

refreshList() {
    sudo sh -c "echo 2-2 > /sys/bus/usb/drivers/usb/unbind"
    sleep 1
    sudo sh -c "echo 2-2 > /sys/bus/usb/drivers/usb/bind"
    sleep 1
}

killer() {
    clear
    echo ""
    echo "WARNING: YOU WILL LOSE ALL DATA ON ATTACHED DISK !"
    echo ""
    sleep 3
    clear
    echo "logging new session..."
    sleep 0.5
    echo "# # # NEW SESSION ON # # #" >> log.txt
    date >> log.txt
    echo "acquiring target..."
    getTarget
    sleep 0.75
    echo "logging target..."
    sleep 0.1
    echo "TARGET ADDED: " >> log.txt
    date >> log.txt
    echo "! ! DEMOLITION IN PROGRESS ! !"
    lsblk -o NAME,MODEL,SERIAL,SIZE | grep $targetname >> log.txt
    dd if=/dev/zero of=$targetdir bs=2M status=progress
    echo "completed..."
    echo "COMPLETED AT: " >> log.txt
    date >> log.txt
    lsblk -o NAME,MODEL,SERIAL,SIZE | grep $targetname >> log.txt
    lsblk -o NAME,MODEL,SERIAL,SIZE | grep $targetname >> destroyedDisksLog.txt
    targetprev=$(lsblk -o NAME,MODEL,SERIAL,SIZE | grep $targetname)
}

refreshList

echo "- - Welcome to DISK DESTROYER - -"
echo "Currtent Version: $ver"
echo ""
echo "Continue? [y/n]"

read -p ">>> " -n 1 -r ans

if [[ "$ans" =~ ^[Yy]$ ]]; then
    echo ""
    echo "Starting..."
    while :
    do
        refreshList
        getTarget
        targetnow=$(lsblk -o NAME,MODEL,SERIAL,SIZE | grep $targetname)
        clear

        if [[ $targetprev = $targetnow ]]; then
            echo "Searching..."
        else
            killer
        fi
        # Exit with keyboardinterupt
    done
elif [[ "$ans" =~ ^[Nn]$ ]]; then
    echo ""
    echo "Stopping..."
    exit
else
    echo "INVALID"
fi
