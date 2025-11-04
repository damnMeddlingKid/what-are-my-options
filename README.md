# Java Optional vs Null Performance Benchmark

This project benchmarks the performance difference between using `Optional<T>`, `null` checks, and primitive operations in Java across different JDK versions.

## Benchmark Overview

The benchmark compares three approaches for handling optional values:

1. **`sumSimple`** - Direct primitive operations with conditional checks (baseline)
2. **`sumNulls`** - Using `null` checks with boxed `Long` objects  
3. **`sumOptional`** - Using `Optional<Long>` with `.isPresent()` and `.get()`

Each benchmark sums numbers from 0 to 1,000,000, filtering out a magic number (7).

## Prerequisites

- **SDKMAN** - Install from [https://sdkman.io/](https://sdkman.io/)
- **Maven** - For building the project
- **Multiple JDK versions** - Install via SDKMAN

### Installing JDKs with SDKMAN

```bash
# Install different JDK versions
sdk install java 11.0.21-tem      # Temurin OpenJDK 11
sdk install java 17.0.9-tem       # Temurin OpenJDK 17  
sdk install java 21.0.1-tem       # Temurin OpenJDK 21
sdk install java 22.ea.32-open    # OpenJDK 22 Early Access
sdk install java 21.0.1-graalce   # GraalVM Community Edition

# List available JDKs
sdk list java
```

## Building the Project

```bash
# Build the benchmark JAR
mvn clean package
```

This creates `target/benchmarks.jar` containing the JMH benchmark suite.

## Running Benchmarks

### Single JDK Version

```bash
# Use current JDK
java -jar target/benchmarks.jar

# Switch JDK and run
sdk use java 17.0.9-tem
java -jar target/benchmarks.jar
```

### Multiple JDK Versions

Use the provided script to automatically test across multiple JDKs:

```bash
# Run with default JDK versions
./run-benchmarks.sh

# Run with specific JDKs
./run-benchmarks.sh 11.0.21-tem 17.0.9-tem 21.0.1-graalce
```

The script will:
- Build the project once
- Switch between specified JDKs using SDKMAN
- Run benchmarks on each JDK
- Save results to `benchmark-results/YYYYMMDD_HHMMSS/`

### Manual JMH Options

```bash
# Custom JMH parameters
java -jar target/benchmarks.jar \
  -f 3 \           # 3 forks
  -wi 5 \          # 5 warmup iterations  
  -i 10 \          # 10 measurement iterations
  -tu ms \         # milliseconds time unit
  -rf json \       # JSON result format
  -rff results.json
```

## Expected Results

Typical performance order (fastest to slowest):
1. **`sumSimple`** - No object allocation, pure primitives
2. **`sumNulls`** - Boxing overhead but simple null checks
3. **`sumOptional`** - Boxing + Optional wrapper overhead

Performance differences vary by JDK version due to:
- JIT compiler optimizations
- Garbage collector improvements  
- Optional implementation changes

## Project Structure

```
.
├── pom.xml                    # Maven configuration with JMH dependencies
├── run-benchmarks.sh          # Multi-JDK benchmark runner
├── src/main/java/com/example/benchmark/
│   └── OptionBenchmark.java   # JMH benchmark class
└── benchmark-results/         # Generated result files
```

## JMH Configuration

- **@Fork(1)** - Single JVM fork per benchmark
- **@Warmup(iterations = 2)** - 2 warmup iterations
- **@Measurement(iterations = 5)** - 5 measurement iterations  
- **@BenchmarkMode(Mode.AverageTime)** - Measure average execution time
- **@OutputTimeUnit(TimeUnit.MICROSECONDS)** - Results in microseconds