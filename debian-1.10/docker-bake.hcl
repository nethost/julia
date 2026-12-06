variable "JULIA_VERSION" {
  default = "1.10.14"
}

variable "REPOSITORIES" {
  default = [
    "docker.io/nethost/julia",
    "ghcr.io/nethost/julia",
    "quay.io/nethost/julia",
    "registry.cn-shanghai.aliyuncs.com/nethost/julia",
  ]
}

group "default" {
  targets = ["slim", "base"]
}

target "common" {
  context    = "."
  dockerfile = "Dockerfile"
  platforms  = ["linux/amd64", "linux/arm64"]
  args       = { JULIA_VERSION = JULIA_VERSION }
}

target "slim" {
  inherits = ["common"]
  target   = "slim"
  tags = [for repo in REPOSITORIES :
    "${repo}:${regex("^[0-9]+[.][0-9]+", JULIA_VERSION)}-slim"
  ]
}

target "base" {
  inherits = ["common"]
  target   = "base"
  tags = flatten([for repo in REPOSITORIES : [
    "${repo}:${regex("^[0-9]+[.][0-9]+", JULIA_VERSION)}",
    "${repo}:${regex("^[0-9]+[.][0-9]+", JULIA_VERSION)}-base",
  ]])
}
