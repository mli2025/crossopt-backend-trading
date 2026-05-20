.PHONY: build test lint clean docker

CMDS := matchengine ordermanager marketgateway tradegateway riskgateway
BIN_DIR := bin
GOFLAGS := -trimpath -ldflags="-s -w"

build:
	@mkdir -p $(BIN_DIR)
	@for cmd in $(CMDS); do \
		echo "Building $$cmd"; \
		go build $(GOFLAGS) -o $(BIN_DIR)/$$cmd ./cmd/$$cmd; \
	done

test:
	go test -race -coverprofile=coverage.txt -covermode=atomic ./...

lint:
	golangci-lint run ./...

clean:
	rm -rf $(BIN_DIR) coverage.txt

docker:
	@for cmd in $(CMDS); do \
		echo "Docker build $$cmd"; \
		docker build -f deployments/Dockerfile.$$cmd -t crossopt-$$cmd:dev .; \
	done
