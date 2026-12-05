# Application image for the SIS C++ CLI (multi-stage build).

# ---------- Stage 1: build ----------
FROM ubuntu:24.04 AS build

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       build-essential cmake libpqxx-dev libpq-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY CMakeLists.txt ./
COPY include/ include/
COPY src/ src/

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build

# ---------- Stage 2: runtime ----------
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends libpqxx-7.8t64 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --no-create-home sis

COPY --from=build /src/build/sis /usr/local/bin/sis

USER sis
ENTRYPOINT ["sis"]
CMD ["--help"]
