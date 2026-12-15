
#!/bin/bash

set -e

echo "=========================================="
echo " Starting DevOps Tools Installation"
echo "=========================================="

# 1. Remove old repository configurations
echo "Cleaning old repository configurations..."

sudo rm -f /etc/apt/sources.list.d/jenkins.list
sudo rm -f /etc/apt/sources.list.d/trivy.list

sudo mkdir -p /etc/apt/keyrings
sudo mkdir -p /usr/share/keyrings

# 2. Update system and install dependencies
echo "Installing basic dependencies..."

sudo apt-get update -y

sudo apt-get install -y \
    fontconfig \
    openjdk-21-jre \
    wget \
    curl \
    gnupg \
    lsb-release \
    ca-certificates \
    apt-transport-https \
    unzip

# 3. Configure Jenkins repository
echo "Configuring Jenkins repository..."

sudo wget -q -O /etc/apt/keyrings/jenkins-keyring.asc \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
    sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# 4. Configure Trivy repository
echo "Configuring Trivy repository..."

curl -fsSL https://aquasecurity.github.io/trivy-repo/deb/public.key | \
    sudo gpg --dearmor --yes -o /usr/share/keyrings/trivy.gpg

echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | \
    sudo tee /etc/apt/sources.list.d/trivy.list > /dev/null

# 5. Configure Helm repository
echo "Configuring Helm repository..."

curl -fsSL https://baltocdn.com/helm/signing.asc | \
    sudo gpg --dearmor --yes -o /usr/share/keyrings/helm.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/helm.gpg] https://baltocdn.com/helm/stable/debian/ all main" | \
    sudo tee /etc/apt/sources.list.d/helm-stable-debian.list > /dev/null

# 6. Configure Kubernetes repository
echo "Configuring Kubernetes repository..."

curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.35/deb/Release.key | \
    sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.35/deb/ /" | \
    sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null

# 7. Update package repositories
echo "Updating all repositories..."

sudo apt-get update -y

# 8. Install Jenkins
echo "Installing Jenkins..."

sudo apt-get install -y jenkins

sudo systemctl enable jenkins
sudo systemctl start jenkins

# 9. Install Docker
echo "Installing Docker..."

sudo apt-get install -y docker.io

sudo systemctl enable docker
sudo systemctl start docker

# Configure Docker permissions
echo "Configuring Docker permissions..."

sudo usermod -aG docker "$SUDO_USER"
sudo usermod -aG docker jenkins

sudo systemctl restart docker
sudo systemctl restart jenkins

# 10. Install Trivy
echo "Installing Trivy..."

sudo apt-get install -y trivy

# 11. Install AWS CLI v2
echo "Installing AWS CLI v2..."

ARCH=$(dpkg --print-architecture)

if [ "$ARCH" = "amd64" ]; then
    AWS_ARCH="x86_64"
elif [ "$ARCH" = "arm64" ]; then
    AWS_ARCH="aarch64"
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" \
    -o awscliv2.zip

unzip -q awscliv2.zip

sudo ./aws/install --update

rm -rf aws awscliv2.zip

# 12. Install Helm
echo "Installing Helm..."

sudo apt-get install -y helm

# 13. Install kubectl
echo "Installing kubectl..."

sudo apt-get install -y kubectl

# 14. Verify installations
echo "=========================================="
echo " Verifying Installed DevOps Tools"
echo "=========================================="

echo "Java:"
java -version

echo "Jenkins:"
jenkins --version

echo "Docker:"
docker --version

echo "Trivy:"
trivy --version

echo "AWS CLI:"
aws --version

echo "Helm:"
helm version

echo "Kubectl:"
kubectl version --client

# 15. Check Jenkins service
echo "=========================================="
echo " Checking Jenkins Service"
echo "=========================================="

sudo systemctl is-active jenkins

# 16. Display Jenkins initial password
echo "=========================================="
echo " Jenkins Initial Admin Password"
echo "=========================================="

sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo ""
echo "=========================================="
echo " All DevOps Tools Installed Successfully!"
echo "=========================================="

echo "IMPORTANT:"
echo "1. Log out and log back in for Docker group permissions."
echo "2. Configure AWS IAM role for AWS access."
echo "3. Configure Jenkins credentials."
echo "4. Access Jenkins at http://EC2_PUBLIC_IP:8080"

