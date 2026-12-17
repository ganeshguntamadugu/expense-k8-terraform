#!/bin/bash

USERID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

ARCH=amd64
PLATFORM=$(uname -s)_$ARCH


if [ $USERID -ne 0 ]
then
    echo "$R Please run this script with root access.$N"
    exit 1 # manually exit if error comes.
else
    echo -e "$G You are super user.$N"
fi

# docker
echo -e "$Y docker$N"
yum install -y yum-utils
yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
yum install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
systemctl start docker
systemctl enable docker
usermod -aG docker ec2-user
echo ""
echo ""

# eksctl
echo -e "$Y eksctl$N"
curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$PLATFORM.tar.gz"
tar -xzf eksctl_$PLATFORM.tar.gz -C /tmp && rm eksctl_$PLATFORM.tar.gz
mv /tmp/eksctl /usr/local/bin
echo ""
echo ""


# kubectl
echo -e "$Y kubectl$N"
curl -O https://s3.us-west-2.amazonaws.com/amazon-eks/1.31.0/2024-09-12/bin/linux/amd64/kubectl
chmod +x ./kubectl
mv kubectl /usr/local/bin/kubectl
echo ""
echo ""

# kubens
echo -e "$Y kubens$N"
git clone https://github.com/ahmetb/kubectx /opt/kubectx
ln -s /opt/kubectx/kubens /usr/local/bin/kubens
echo ""
echo ""

#Helm
echo -e "$Y helm$N"
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh
echo ""
echo ""

#k9S
echo -e "$Y k9S$N"
curl -sS https://webinstall.dev/k9s | bash
echo ""
echo ""


# Apache Benchmark
echo -e "$Y apache benchmark$N"
sudo dnf install -y httpd-tools
