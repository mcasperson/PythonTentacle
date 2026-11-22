FROM registry.fedoraproject.org/fedora-toolbox:44

# Install required utilities and the critical .NET globalization library (libicu)
RUN dnf install -y \
    wget \
    tar \
    libicu \
    python3 \
    python3-pip \
    && dnf clean all

# 2. BULLETPROOF PYTHON SETUP: Bake modules directly into the global interpreter path
RUN python3 -m pip install --break-system-packages --upgrade pip && \
    python3 -m pip install --break-system-packages pycryptodome pyyaml slack-sdk

RUN curl -L -o /tmp/powershell.tar.gz https://github.com/PowerShell/PowerShell/releases/download/v7.6.6/powershell-7.6.6-linux-x64.tar.gz && \
    mkdir -p /opt/microsoft/powershell/7 && \
    tar zxf /tmp/powershell.tar.gz -C /opt/microsoft/powershell/7 && \
    chmod +x /opt/microsoft/powershell/7/pwsh && \
    ln -s /opt/microsoft/powershell/7/pwsh /usr/bin/pwsh

# Install kubectl
ARG KUBECTL_VERSION=v1.37.2
RUN curl -L -o /usr/local/bin/kubectl https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl && \
    chmod +x /usr/local/bin/kubectl

# Install Helm
ARG HELM_VERSION=v4.3.2
RUN curl -L -o /tmp/helm.tar.gz https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz && \
    tar zxf /tmp/helm.tar.gz -C /tmp && \
    mv /tmp/linux-amd64/helm /usr/local/bin/helm && \
    chmod +x /usr/local/bin/helm && \
    rm -rf /tmp/helm.tar.gz /tmp/linux-amd64

# 2. Set up the official Octopus Tentacle RPM repository
RUN wget https://rpm.octopus.com/tentacle.repo -O /etc/yum.repos.d/tentacle.repo

# 3. Install PowerShell and the Octopus Tentacle permanently into the image layers
RUN dnf install -y tentacle && dnf clean all

# Ensure the default configuration directory exists
RUN mkdir -p /etc/octopus/Tentacle

# Forces .NET apps to fall back to invariant mode if a system locale isn't found
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

# Install pip packages globally
ENV PIP_BREAK_SYSTEM_PACKAGES=1

# Disable docker in docker
ENV DISABLE_DIND=True

# Copy our entrypoint startup script into the container image
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Set the entrypoint to run the script when systemd/quadlet boots the container
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
