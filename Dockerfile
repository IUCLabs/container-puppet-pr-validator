ARG REGISTRY=artifactapi.k8s.syd1.au.unkin.net/docker-internal
ARG BASE_VERSION=0.2.1
ARG BASE_IMAGE_NAME=almalinux9

FROM ${REGISTRY}/${BASE_IMAGE_NAME}:${BASE_VERSION} AS image
ARG DISTRO=alma9
COPY distros/${DISTRO}/ /tmp/distro/
# DL3041: versions are pinned by the estate dnf repos. SC2086: $PACKAGES is a word list.
# hadolint ignore=DL3041,SC2086
RUN set -eux; \
    . /tmp/distro/distro.env; \
    dnf -y group install "Development Tools"; \
    dnf install -y $PACKAGES; \
    dnf clean all; \
    rm -rf /var/cache/dnf /tmp/distro
CMD ["/bin/bash"]

# Never pushed: building it runs the smoke test, so a failure fails the build.
FROM image AS test
COPY test/ /tmp/test/
RUN /tmp/test/smoke.sh
