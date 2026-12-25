#!/bin/bash

echo -e "\e[32mUpdating\e[39m"
apt update

set -e
trap 'echo "[ERROR] Error in line $LINENO when executing: $BASH_COMMAND"' ERR

INSTALL_DIRECTORY="/usr/local/adsb"
mkdir -p "${INSTALL_DIRECTORY}"

apt install -y lsb-release

## Detect OS 
OS_ID=`lsb_release -si`
OS_RELEASE=`lsb_release -sr`
OS_VERSION=`lsb_release -sc`
OS_EQV_VERSION=""
echo " "
echo -e "\e[35mDETECTED OS VERSION" ${OS_ID} ${OS_RELEASE} ${OS_VERSION}  "\e[39m"
sleep 3
echo " "
## DEBIAN
if [[ ${OS_VERSION} == stretch ]]; then
  OS_EQV_VERSION=stretch
elif [[ ${OS_VERSION} == buster ]]; then
  OS_EQV_VERSION=buster
elif [[ ${OS_VERSION} == bullseye ]]; then
  OS_EQV_VERSION=bullseye
elif [[ ${OS_VERSION} == bookworm ]]; then
  OS_EQV_VERSION=bookworm
elif [[ ${OS_VERSION} == trixie ]]; then
  OS_EQV_VERSION=trixie
elif [[ ${OS_VERSION} == forky ]]; then
  OS_EQV_VERSION=trixie

## UBUNTU
elif [[ ${OS_VERSION} == bionic ]]; then
  OS_VERSION=stretch
elif [[ ${OS_VERSION} == focal ]]; then
  OS_EQV_VERSION=buster
elif [[ ${OS_VERSION} == jammy ]]; then
  OS_EQV_VERSION=bullseye
elif [[ ${OS_VERSION} == kinetic ]]; then
  OS_EQV_VERSION=bullseye
elif [[ ${OS_VERSION} == lunar || ${OS_VERSION} == mantic ]]; then
  OS_EQV_VERSION=bookworm
elif [[ ${OS_VERSION} == noble || ${OS_VERSION} == resolute || ${OS_VERSION} == tenacious ]]; then
  OS_EQV_VERSION=trixie

## LINUX MINT
elif [[ ${OS_VERSION} == tara || ${OS_VERSION} == tessa || ${OS_VERSION} == tina || ${OS_VERSION} == tricia ]]; then
  OS_EQV_VERSION=stretch
elif [[ ${OS_VERSION} == una || ${OS_VERSION} == uma || ${OS_VERSION} == ulyana || ${OS_VERSION} == ulyssa ]]; then
  OS_EQV_VERSION=buster
elif [[ ${OS_VERSION} == vanessa || ${OS_VERSION} == vera || ${OS_VERSION} == victoria || ${OS_VERSION} == virginia ]]; then
  OS_EQV_VERSION=bullseye
elif [[ ${OS_VERSION} == faye || ${OS_VERSION} == wilma || ${OS_VERSION} == xia || ${OS_VERSION} == zara ]]; then
  OS_EQV_VERSION=bookworm
elif [[ ${OS_VERSION} == gigi ]]; then
  OS_EQV_VERSION=trixie

## KALI LINUX
elif [[ ${OS_ID} == Kali && ${OS_RELEASE%.*} == 2021 ]]; then
  OS_EQV_VERSION=buster
elif [[ ${OS_ID} == Kali && ${OS_RELEASE%.*} == 2022 ]]; then
  OS_EQV_VERSION=bullseye
elif [[ ${OS_ID} == Kali && ${OS_RELEASE%.*} == 2023 ]]; then
  OS_EQV_VERSION=bookworm
elif [[ ${OS_ID} == Kali && ${OS_RELEASE%.*} == 2024 ]]; then
  OS_EQV_VERSION=bookworm

## Devuan
elif [[ ${OS_VERSION} == excalibur ]]; then
  OS_EQV_VERSION=trixie
elif [[ ${OS_VERSION} == "freia ceres" ]]; then
  OS_EQV_VERSION=trixie

## ANY OTHER
else
   echo -e "\e[01;31mdont know how to install on" ${OS_ID} ${OS_RELEASE} ${OS_VERSION} "\e[39m"
   exit
fi

echo -e "\e[36mBUILDING PACKAGE USING VERSION" ${OS_EQV_VERSION} "\e[39m"

echo -e "\e[32mInstalling build tools\e[39m"
apt install -y \
git \
build-essential \
debhelper \
lighttpd

cd  ${INSTALL_DIRECTORY}

if [[ -d piaware-web ]];
then
echo -e "\e[32mRenaming existing piaware-web folder by adding prefix \"old\" \e[39m"
sudo mv piaware-web piaware-web-old-$RANDOM
fi

echo -e "\e[32mCloning piaware-web source code \e[39m"
git clone --depth 1 -b dev https://github.com/flightaware/piaware-web

cd  ${INSTALL_DIRECTORY}/piaware-web
echo -e "\e[32mbuilding piaware-web package \e[39m"
./prepare-build.sh ${OS_EQV_VERSION}
cd  ${INSTALL_DIRECTORY}/piaware-web/package-${OS_EQV_VERSION}

dpkg-buildpackage -b --no-sign
VER=$(grep "Version:" debian/piaware-web/DEBIAN/control | sed 's/^Version: //')

echo -e "\e[32mInstalling piaware-web package \e[39m"
cd ../
dpkg -i piaware-web_${VER}_all.deb
service lighttpd force-reload
if [[ `ps --no-headers -o comm 1` == "systemd" ]]; then
   systemctl enable lighttpd
   systemctl restart lighttpd
else
   update-rc.d lighttpd defaults
   service lighttpd restart
fi

echo ""
echo -e "\e[32mPIAWARE-WEB INSTALLATION COMPLETED \e[39m"
echo ""
echo -e "\e[32mIn your browser, go to web interface at\e[39m"
echo -e "\e[39m     $(ip route | grep -m1 -o -P 'src \K[0-9,.]*') \e[39m"
echo -e "\e[32m     OR\e[39m"
echo -e "\e[39m     $(ip route | grep -m1 -o -P 'src \K[0-9,.]*'):80 \e[39m"
echo ""
echo -e "\e[1;32mSource code and compiled .deb package are saved in:\e[0;39m"
echo -e "\e[1;33m    ${INSTALL_DIRECTORY}/piaware-web \e[0;39m"
echo ""
