#!/bin/bash

set -e

USERID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"


ARCH=amd64
PLATFORM=$(uname -s)_$ARCH


# Root user validation
if [ "$USERID" -ne 0 ]; 
then
    echo -e "$R Please run this script with root access.$N"
    exit 1
else
    echo -e "$G You are super user.$N"
fi


# Validation function
VALIDATE() {
    if [ "$1" -ne 0 ]; then
        echo -e "$2...$R FAILURE $N"
        exit 1
    else
        echo -e "$2...$G SUCCESS $N"
    fi
}


# Docker
echo -e "$Y Docker $N"

if command -v docker &>/dev/null; then
    echo "Docker is already installed. Skipping installation."
else
    yum install -y yum-utils
    VALIDATE $? "Yum utils installation"

    yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
    VALIDATE $? "Docker repository configuration"

    yum install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    VALIDATE $? "Docker installation"
fi

systemctl enable --now docker
VALIDATE $? "Docker service"

if ! id ec2-user | grep -q '\bdocker\b'; then
    usermod -aG docker ec2-user
    VALIDATE $? "Adding ec2-user to Docker group"
else
    echo "ec2-user is already in Docker group. Skipping."
fi

echo ""


# eksctl
echo -e "$Y eksctl $N"

if command -v eksctl &>/dev/null; then
    echo "eksctl is already installed. Skipping installation."
else
    curl -fsSLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$PLATFORM.tar.gz"
    VALIDATE $? "eksctl download"

    tar -xzf "eksctl_$PLATFORM.tar.gz" -C /tmp
    VALIDATE $? "eksctl extraction"

    install -m 0755 /tmp/eksctl /usr/local/bin/eksctl
    VALIDATE $? "eksctl installation"

    rm -f "eksctl_$PLATFORM.tar.gz" /tmp/eksctl
fi

echo ""


# kubectl
echo -e "$Y kubectl $N"

if command -v kubectl &>/dev/null; then
    echo "kubectl is already installed. Skipping installation."
else
    curl -fsSLo /tmp/kubectl https://s3.us-west-2.amazonaws.com/amazon-eks/1.31.0/2024-09-12/bin/linux/amd64/kubectl
    VALIDATE $? "kubectl download"

    install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
    VALIDATE $? "kubectl installation"

    rm -f /tmp/kubectl
fi

echo ""


# kubens
echo -e "$Y kubens $N"

if command -v kubens &>/dev/null; then
    echo "kubens is already installed. Skipping installation."
else
    if [ ! -d /opt/kubectx ]; then
        git clone https://github.com/ahmetb/kubectx /opt/kubectx
        VALIDATE $? "kubectx clone"
    fi

    if [ ! -e /usr/local/bin/kubens ]; then
        ln -s /opt/kubectx/kubens /usr/local/bin/kubens
        VALIDATE $? "kubens installation"
    fi
fi

echo ""


# Helm
echo -e "$Y Helm $N"

if command -v helm &>/dev/null; then
    echo "Helm is already installed. Skipping installation."
    helm version
else
    curl -fsSL -o /tmp/helm.tar.gz \
      https://get.helm.sh/helm-v4.3.3-linux-amd64.tar.gz

    VALIDATE $? "Helm download"

    tar -xzf /tmp/helm.tar.gz -C /tmp
    VALIDATE $? "Helm extraction"

    install -m 0755 /tmp/linux-amd64/helm /usr/local/bin/helm
    VALIDATE $? "Helm installation"

    rm -rf /tmp/helm.tar.gz /tmp/linux-amd64

    export PATH="/usr/local/bin:$PATH"

    command -v helm
    VALIDATE $? "Helm verification"

    helm version
    VALIDATE $? "Helm version check"
fi

echo ""


# k9s
echo -e "$Y k9s $N"

if command -v k9s &>/dev/null; then
    echo "k9s is already installed. Skipping installation."
else
    curl -fsSL https://webinstall.dev/k9s | bash
    VALIDATE $? "k9s installation"
fi

echo ""


# Apache Benchmark
echo -e "$Y Apache Benchmark $N"

if command -v ab &>/dev/null; then
    echo "Apache Benchmark is already installed. Skipping installation."
else
    dnf install -y httpd-tools
    VALIDATE $? "Apache Benchmark installation"
fi

echo ""
echo -e "$G All tools installation completed successfully.$N"
