FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal

ARG TARGETARCH

RUN set -eux; \
    case "${TARGETARCH:-amd64}" in \
        arm64) A=aarch64 ;; \
        amd64) A=x86_64 ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}"; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/aws-emulator.rpm \
      "https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-${A}.rpm"; \
    rpm -K --nosignature /tmp/aws-emulator.rpm; \
    rpm -i --nosignature /tmp/aws-emulator.rpm; \
    rm -f /tmp/aws-emulator.rpm

ENTRYPOINT ["aws-emulator", "-b", "0.0.0.0"]
