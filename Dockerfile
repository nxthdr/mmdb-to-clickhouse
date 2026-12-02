# Cross-compile natively on the build platform; the binary is static, so the
# runtime image only needs the binary itself.
FROM --platform=$BUILDPLATFORM golang:1.27 AS builder
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath -ldflags="-s -w" -o /out/mmdb-to-clickhouse .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=builder /out/mmdb-to-clickhouse /mmdb-to-clickhouse
ENTRYPOINT ["/mmdb-to-clickhouse"]
