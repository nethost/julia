# Julia Container

`1.13` and `1.13-base` are the same Linux amd64 and arm64 runtime image. It runs Julia 1.13.4 on `nethost/debian:13-base`.

`1.10` and `1.10-base` are the same runtime image for the Julia LTS release, currently 1.10.14. `1.13-slim` and `1.10-slim` are development images on `nethost/debian:13-slim`, with the Debian build toolchain, Bash and APT.

Both images run as `root` (UID 0), keep Julia's package depot under `/root/.julia`, and include CA certificates for package downloads. The base runtime uses Tini and Julia directly and contains no shell. The slim image starts Tini before the shell entrypoint in `/home/julia/app`.

```sh
docker run --rm nethost/julia:1.13 --version
docker run --rm nethost/julia:1.13 -e 'println(VERSION)'
docker run --rm -it -v "$PWD:/home/julia/app" -w /home/julia/app nethost/julia:1.13-slim
```

## Build

Run a version's build script to build its runtime and development images for amd64 and arm64. `--print` shows the configured targets and tags. Publishing requires an explicit `--push`.

```sh
./debian-1.13/build.sh --print
./debian-1.13/build.sh
./debian-1.10/build.sh
```

For a patch update, change `JULIA_VERSION` in both the Dockerfile and Bake file, then update the amd64 and arm64 SHA-256 values in the Dockerfile. The build verifies each archive checksum and GPG signature, then checks the installed Julia version.

The `1.13` tags follow Julia's current stable release. The `1.10` tags follow its LTS release. The retired 1.11 build recipe has been removed; this does not delete any existing registry tags.
