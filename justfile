default:
    just --list

rebuild:
    sudo nixos-rebuild switch --flake .

test:
    sudo nixos-rebuild test --flake .

# inspired by https://github.com/eh8/chenglab/blob/main/.justfile
deploy host local_build="true" user="leon":
    #!/usr/bin/env bash
    set -euo pipefail

    # used to extract the host ip from the host definition file
    host_file="./modules/hosts/{{ host }}/host.json"

    if [[ ! -f "$host_file" ]]; then
        echo "Error: host definition not found: $host_file" >&2
        exit 1
    fi

    host_ip=$(jq -r '.ipv4 // empty' "$host_file")

    if [[ -z "$host_ip" ]]; then
        echo "Error: no IPv4 address found for host '{{ host }}'" >&2
        exit 1
    fi

    target_host="{{ user }}@$host_ip"

    # build locally by default
    build_host_args=()
    if [[ "{{ local_build }}" != "true" ]]; then
        build_host_args=(--build-host "$target_host")
    fi

    echo "Deploying {{ host }} to {{ user }}@$host_ip"

    nixos-rebuild switch \
        --flake ".#{{ host }}" \
        --target-host "$target_host" \
        "${build_host_args[@]}" \
        --sudo

update:
    nix flake update

check:
    nix flake check

clean:
    sudo nix-collect-garbage -d && nix-collect-garbage -d

build-lxc host:
    nixos-rebuild build-image --image-variant proxmox-lxc --flake .#{{ host }}
    mkdir -p images/
    cp --reflink=auto result/tarball/*.tar.xz images/{{ host }}.tar.xz
    rm result

tf *args:
    @cd terraform/testing && terraform {{ args }}

tf-prod *args:
    @cd terraform/prod && terraform {{ args }}
