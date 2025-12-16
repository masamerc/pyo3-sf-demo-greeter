.PHONY: build-native build-linux-x86 build-linux-arm build-all zip-x86 zip-arm zip-all publish

##### Build for native platform (筆者はmacos) #####
build-native:
	uvx maturin build --release --out dist

##### Build for linux x86_64 #####
# 補足:
# - maturinのDockerイメージはデフォルトで/ioディレクトリをワーキングディレクトリとして想定する
# - よって/ioをマウントすることでホストの`/dist`にもビルドされる
# (参考: https://github.com/PyO3/maturin/blob/d6d23cf97d19c327b10e51a1f7b6b87f662464b6/Dockerfile#L57)
build-linux-x86:
	docker run --rm -v $(shell pwd):/io \
		--platform linux/amd64 \
		ghcr.io/pyo3/maturin:latest \
		build --release --out dist --target x86_64-unknown-linux-gnu

##### Build for linux aarch64 #####
build-linux-arm:
	docker run --rm -v $(shell pwd):/io \
		--platform linux/arm64 \
		ghcr.io/pyo3/maturin:latest \
		build --release --out dist --target aarch64-unknown-linux-gnu

##### Build All #####
build-all: build-native build-linux-x86 build-linux-arm
	@echo "All wheels built."
	@ls -lh dist/

##### ZIP for x86_64 #####
zip-x86: build-linux-x86
	@echo "Creating ZIP for x86_64..."
	@rm -rf /tmp/pyo3-sf-demo-greeter-extract
	@mkdir -p /tmp/pyo3-sf-demo-greeter-extract
	@cd /tmp/pyo3-sf-demo-greeter-extract && \
		unzip -q $(shell pwd)/dist/*-manylinux_2_17_x86_64*.whl
	@cd /tmp/pyo3-sf-demo-greeter-extract && \
		zip -r $(shell pwd)/dist/pyo3-sf-demo-greeter-x86.zip pyo3_sf_demo_greeter/
	@rm -rf /tmp/pyo3-sf-demo-greeter-extract
	@echo "Created: dist/pyo3-sf-demo-greeter-x86.zip"

##### ZIP for aarch64 #####
zip-arm: build-linux-arm
	@echo "Creating ZIP for aarch64..."
	@rm -rf /tmp/pyo3-sf-demo-greeter-extract
	@mkdir -p /tmp/pyo3-sf-demo-greeter-extract
	@cd /tmp/pyo3-sf-demo-greeter-extract && \
		unzip -q $(shell pwd)/dist/*-manylinux_2_17_aarch64*.whl
	@cd /tmp/pyo3-sf-demo-greeter-extract && \
		zip -r $(shell pwd)/dist/pyo3-sf-demo-greeter-aarch.zip pyo3_sf_demo_greeter/
	@rm -rf /tmp/pyo3-sf-demo-greeter-extract
	@echo "Created: dist/pyo3-sf-demo-greeter-aarch.zip"

##### ZIP All #####
zip-all: zip-x86 zip-arm
	@echo "All ZIP files created:"
	@ls -lh dist/*.zip

##### Publish to PyPI #####
publish: build-all
	@uvx twine upload dist/*.whl
