# Manual Build: YYYY-MM-DD
# Use go-toolset as the builder image
# Once built, copys GO executable to a smaller image and runs it from there

FROM registry.access.redhat.com/hi/go:1.27.4-fips-builder@sha256:b1b67dee715182667391b1dd518a3935a95f2360fd96fc633d34a410bd592e1e as builder

WORKDIR /go/src/app

COPY go.mod go.sum ./

USER root

ENV PATH="/usr/local/go/bin:${PATH}"

RUN go mod download
COPY . .

RUN make

FROM registry.access.redhat.com/hi/core-runtime:2.43-openssl-fips-builder@sha256:49aa1e8e59673b15432ecb98a43cedf36a650c5ed4b2f35a08a0970f2e5b52d6

WORKDIR /

LABEL name="entitlements-api-go" \
      summary="Red Hat Entitlements API Service" \
      description="Go-based API service that manages user entitlements for Red Hat products, acting as a proxy to backend services including subscriptions and compliance" \
      io.k8s.description="Go-based API service that manages user entitlements for Red Hat products, acting as a proxy to backend services including subscriptions and compliance" \
      io.k8s.display-name="Red Hat Entitlements API" \
      io.openshift.tags="insights,entitlements,api,subscriptions,compliance" \
      com.redhat.component="entitlements-api-go" \
      version="1.0" \
      release="1" \
      vendor="Red Hat, Inc." \
      url="https://github.com/RedHatInsights/entitlements-go-api" \
      distribution-scope="private" \
      maintainer="platform-accessmanagement@redhat.com"

# Copy GO executable file and need directories from the builder image
COPY --from=builder /go/src/app/entitlements-api-go ./entitlements-api-go
COPY --from=builder /go/src/app/bundle-sync ./bundle-sync
COPY apispec ./apispec
COPY bundles ./bundles
COPY licenses /licenses

ENV GODEBUG=fips140=on

USER 1001

CMD ["/entitlements-api-go"]