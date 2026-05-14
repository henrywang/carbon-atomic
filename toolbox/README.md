# bootc Development Toolbox

A Fedora 43 toolbox container for bootc development and testing.

## Features

- **bootc build dependencies**: libzstd-devel, ostree-devel, openssl-devel, cargo-rpm-macros
- **Testing tools**: tmt, bcvk (bootc virtualization kit)
- **VM support**: qemu-kvm, virtiofsd, libvirt-client, virt-install
- **Fedora packaging**: koji, mock, fedpkg, rpkg, rpm-build

## Build

Build locally:

```bash
podman build -t bootc-toolbox:latest -f toolbox/Containerfile toolbox/
```

Or pull from GitHub Container Registry (after CI builds):

```bash
podman pull ghcr.io/henrywang/carbon-atomic-toolbox:latest
```

## Usage

### Create and Enter Toolbox

```bash
# Create toolbox from local image
toolbox create --image localhost/bootc-toolbox:latest bootc-dev

# Or from registry
toolbox create --image ghcr.io/henrywang/carbon-atomic-toolbox:latest bootc-dev

# Enter toolbox
toolbox enter bootc-dev
```

### Build bootc

Inside the toolbox:

```bash
git clone https://github.com/bootc-dev/bootc.git
cd bootc
cargo build --release
```

### Run Tests with bcvk

bcvk connects to the host's libvirtd. Ensure libvirt is running on the host:

```bash
# On host
sudo systemctl enable --now libvirtd
sudo usermod -a -G libvirt $USER
```

Inside the toolbox:

```bash
# Run a bootc image as ephemeral VM
bcvk run quay.io/centos-bootc/centos-bootc:stream10

# Create persistent VM with libvirt
bcvk libvirt run --name my-test-vm quay.io/fedora/fedora-bootc:43

# List VMs
bcvk libvirt list

# Generate disk image
bcvk to-disk --format=qcow2 localhost/my-image output.qcow2
```

### Run Tests with tmt

```bash
# Run bootc tests
cd bootc
tmt run
```

## Manage Toolbox

```bash
# List toolboxes
toolbox list

# Stop toolbox
podman stop bootc-dev

# Remove toolbox
toolbox rm bootc-dev
```
