#!/bin/bash

# Script to run JMH benchmarks across different JDK versions using SDKMAN
# Usage: ./run-benchmarks.sh [JDK_VERSIONS...]
# Example: ./run-benchmarks.sh 11.0.21-tem 17.0.9-tem 21.0.1-tem 22.ea.32-open

set -e

# Source SDKMAN
source "$HOME/.sdkman/bin/sdkman-init.sh"

# Default JDK versions to test if none provided
DEFAULT_JDKS=(
    "11.0.27-tem"      # Temurin OpenJDK 11
    "17.0.15-tem"      # Temurin OpenJDK 17
    "21.0.7-tem"       # Temurin OpenJDK 21
    "24.0.1-tem"       # Temurin OpenJDK 24
    "24.0.1-zulu"      # Azul Zulu 24
    "21.0.1-graalce"   # GraalVM Community Edition 21
    "24.0.1-graalce"   # GraalVM Community Edition 24
)

# Use provided JDKs or defaults
JDKS=("${@:-${DEFAULT_JDKS[@]}}")

echo "Starting JMH benchmarks across ${#JDKS[@]} JDK versions..."
echo "JDKs to test: ${JDKS[*]}"
echo ""

# Create results directory
RESULTS_DIR="benchmark-results/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$RESULTS_DIR"

# Store original JDK
ORIGINAL_JDK=$(sdk current java | grep -o '[0-9][^|]*' | head -1 | xargs)
echo "Original JDK: $ORIGINAL_JDK"

# Run benchmarks for each JDK
for jdk in "${JDKS[@]}"; do
    echo "=================================================="
    echo "Testing with JDK: $jdk"
    echo "=================================================="
    
    # Check if JDK is available
    if ! sdk list java | grep -q "$jdk"; then
        echo "JDK $jdk not found. Please install it first with: sdk install java $jdk"
        continue
    fi
    
    # Switch to the JDK
    echo "Switching to JDK $jdk..."
    sdk use java "$jdk"
    
    # Verify Java version
    echo "Java version:"
    java -version
    echo ""
    
    # Build the project with this JDK
    echo "Building project with $jdk..."
    mvn clean package -q || {
        echo "Build failed with JDK $jdk, skipping..."
        continue
    }
    
    # Run the benchmark
    echo "Running benchmark..."
    RESULT_FILE="$RESULTS_DIR/benchmark_${jdk//[.\/:]/_}.txt"
    
    java -jar target/benchmarks.jar \
        -rf text \
        -rff "$RESULT_FILE" \
        -f 1 \
        -wi 2 \
        -i 5 \
        -tu us \
        || {
        echo "Benchmark failed with JDK $jdk"
        continue
    }
    
    echo "Results saved to: $RESULT_FILE"
    echo ""
done

# Restore original JDK
echo "Restoring original JDK: $ORIGINAL_JDK"
sdk use java "$ORIGINAL_JDK"

echo "=================================================="
echo "All benchmarks completed!"
echo "Results saved in: $RESULTS_DIR"
echo "=================================================="