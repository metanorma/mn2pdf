#!make
ifeq ($(OS),Windows_NT)
SHELL ?= cmd
else
SHELL ?= /bin/bash
endif

JAR_VERSION := 2.85
JAR_FILE := mn2pdf-$(JAR_VERSION).jar
CARGO_MANIFEST := backend-rs/Cargo.toml

# Production build/test path: Arrolio Rust backend (no Java invocation).
all: rust

rust:
	cargo build --release --manifest-path $(CARGO_MANIFEST) --locked

test: test-rust

test-rust:
	cargo test --release --manifest-path $(CARGO_MANIFEST) --locked -- --nocapture

# Reference-only Java/Saxon/FOP implementation, preserved as the parity
# oracle and rollback path. Never invoked by the production backend.
java-reference: target/$(JAR_FILE)

target/$(JAR_FILE):
	mvn --settings settings.xml -DskipTests clean package shade:shade

java-reference-test: target/$(JAR_FILE)
	mvn --settings settings.xml test surefire-report:report

# Regenerate the frozen oracle artifacts from the Java reference build.
# Reference maintenance only; requires a JDK and Maven.
oracle: target/$(JAR_FILE)
	bash scripts/regen-oracle.sh

# Publish the Java reference jar to GitHub Packages (reference only).
deploy-reference:
	mvn --settings settings.xml -Dmaven.test.skip=true clean deploy shade:shade

clean:
	cargo clean --manifest-path $(CARGO_MANIFEST) || true
	if command -v mvn >/dev/null 2>&1; then mvn clean; fi

.PHONY: all rust test test-rust java-reference java-reference-test oracle deploy-reference clean
