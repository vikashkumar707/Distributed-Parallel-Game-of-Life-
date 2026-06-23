FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies including CA certs and git
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    ca-certificates \
    libeigen3-dev \
    libopenmpi-dev \
    openmpi-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY . .

ENV ENABLE_GUI=OFF

RUN mkdir -p build && cd build && cmake -DENABLE_DEBUG=OFF -DENABLE_GUI=OFF .. && make -j$(nproc)


# ========================
# Stage 2: Runtime
# ========================
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV GOL_NUM_MPI_PROCS=4

# Install MPI runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    libopenmpi-dev \
    openmpi-bin \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy built binary from builder
COPY --from=builder /app/build/game_of_life /app/game_of_life

# Copy required files (e.g., input.txt if needed at runtime)
COPY --from=builder /app /app

# Default command: Run headless simulation with mpirun
ENTRYPOINT ["sh", "-c", "mpirun -np ${GOL_NUM_MPI_PROCS} ./game_of_life -n"]
