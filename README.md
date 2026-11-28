# container-puppet-pr-validator

Container image for validating Puppet code (pre-commit hooks for puppet-lint,
parser validate, ERB/EPP and Ruby checks): Ruby, the gem build toolchain and
`uv`, on the [container-base](https://github.com/IUCLabs/container-base)
`almalinux9` image.

Published as `artifactapi.k8s.syd1.au.unkin.net/docker-internal/puppet-pr-validator:<version>`
(and `:<version>-alma9`) on `v*` tags by the shared `container-image` workflow.

## Make

    make build              # build every distro locally
    make test               # build the smoke-test stage of every distro
    make clean              # remove locally built images
    make pre-commit         # uvx pre-commit run --all-files
    make patch|minor|major  # tag and push the next release
