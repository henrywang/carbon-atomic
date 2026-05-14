# Carbon Atomic - Build Commands
# Usage: just <recipe>

# Configuration
# registry := "ghcr.io"
registry := "localhost"
image := "carbon-atomic"
tag := "latest"
image_ref := registry + "/" + image + ":" + tag
toolbox_image := "bootc-toolbox"
toolbox_ref := registry + "/" + toolbox_image + ":" + tag

# List available recipes
default:
    @just --list

# Build container image locally
build:
    podman build -t {{ image_ref }} .

# Build container image (no cache)
build-fresh:
    podman build --no-cache -t {{ image_ref }} .

# Build anaconda-iso installer
build-iso: build
    mkdir -p output
    sudo podman run \
        --rm -it --privileged --pull=newer \
        --security-opt label=type:unconfined_t \
        -v ./config.toml:/config.toml:ro \
        -v ./output:/output \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        quay.io/centos-bootc/bootc-image-builder:latest \
        --type anaconda-iso \
        --rootfs btrfs \
        {{ image_ref }}
    @echo ""
    @echo "ISO created: output/bootiso/install.iso"

# Build ISO from remote registry (skip local build)
build-iso-remote:
    mkdir -p output
    sudo podman run \
        --rm -it --privileged --pull=newer \
        --security-opt label=type:unconfined_t \
        -v ./config.toml:/config.toml:ro \
        -v ./output:/output \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        quay.io/centos-bootc/bootc-image-builder:latest \
        --type anaconda-iso \
        --rootfs btrfs \
        {{ image_ref }}

# Build qcow2 for VM testing
build-qcow2: build
    mkdir -p output
    sudo podman run \
        --rm -it --privileged --pull=newer \
        --security-opt label=type:unconfined_t \
        -v ./output:/output \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        quay.io/centos-bootc/bootc-image-builder:latest \
        --type qcow2 \
        --rootfs btrfs \
        {{ image_ref }}
    @echo ""
    @echo "QCOW2 created: output/qcow2/disk.qcow2"

# Push image to registry
push: build
    podman push {{ image_ref }}

# Lint Containerfile
lint:
    podman run --rm -i hadolint/hadolint < Containerfile || true

# Clean build artifacts
clean:
    rm -rf output/
    @echo "Cleaned output directory."

# Install user configs (run install.sh)
install:
    ./install.sh

# Test qcow2 in QEMU
test-vm:
    #!/usr/bin/env bash
    if [ ! -f output/qcow2/disk.qcow2 ]; then
        echo "Run 'just build-qcow2' first"
        exit 1
    fi
    qemu-system-x86_64 \
        -M accel=kvm \
        -cpu host \
        -smp 4 \
        -m 8192 \
        -bios /usr/share/OVMF/OVMF_CODE.fd \
        -drive file=output/qcow2/disk.qcow2,format=qcow2 \
        -display gtk

# Build toolbox container image
toolbox-build:
    podman build -t {{ toolbox_ref }} -f toolbox/Containerfile toolbox/

# Create toolbox from local image
toolbox-create: toolbox-build
    toolbox create --image {{ toolbox_ref }} bootc-dev

# Enter bootc-dev toolbox
toolbox-enter:
    toolbox enter bootc-dev
