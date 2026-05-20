# -----------------------
# Configurable variables
# -----------------------

ENV_NAME ?= jupyterlite-gef
ENV_FILE ?= build_environment/environment.yml
BUILD_DIR ?= _output
ROOT_DIR := $(shell pwd)

# Commands
CONDA ?= conda
JUPYTER_LITE ?= jupyter lite

# -----------------------
# Environment management
# -----------------------

.PHONY: env
env:
	$(CONDA) env create -f $(ENV_FILE) -n $(ENV_NAME) || \
	$(CONDA) env update -f $(ENV_FILE) -n $(ENV_NAME)

.PHONY: env-remove
env-remove:
	$(CONDA) env remove -n $(ENV_NAME)

# -----------------------
# Build JupyterLite site
# -----------------------

.PHONY: build
build:
	$(CONDA) run -n $(ENV_NAME) \
		$(JUPYTER_LITE) build \
		--output-dir $(BUILD_DIR)

clean:
	rm -rf $(BUILD_DIR) cockle_wasm_env \
	.jupyterlite.doit.db \
	.cockle_temp \
	cockle-config.json 

# -----------------------
# Serve locally (optional)
# -----------------------

.PHONY: serve
serve:
	python -m http.server --directory $(BUILD_DIR)

# -----------------------
# Deploy to GitHub Pages
# -----------------------

.PHONY: publish
publish:
	$(CONDA) run -n $(ENV_NAME) \
		ghp-import -n -p -f $(abspath $(BUILD_DIR))