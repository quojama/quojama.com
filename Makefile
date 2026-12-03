# VSS のバージョンは固定する（latest だと破壊的変更がそのまま本番に入るため）
# 上げるときは VSS_VERSION と VSS_SHA256_* を一緒に更新する
# （ハッシュは gh api repos/veltiosoft/vss/releases/tags/<版> -q '.assets[] | "\(.name) \(.digest)"' で見られる）
VSS_VERSION ?= v0.21.0
VSS_RELEASE_URL = https://github.com/veltiosoft/vss/releases/download/$(VSS_VERSION)
VSS_SHA256_LINUX_AMD64 ?= a6bd846ff122c85e6284cc3756d8242d51df88beb3d4cac5f8985638839c0f77
VSS_SHA256_DARWIN_ARM64 ?= 52a24f386318de3ff4c91696bf4e113ffc3d6afda04b307f558694782ce42024
VSS_SHA256_WINDOWS_AMD64 ?= 63022ea4c81d1178cb6466b42630329dd1814c052bec464f8b8b304b51cc59de

.PHONY: clean clean-win setup setup-mac setup-win build build-win serve serve-win

clean:
	rm -rf ./vss_* ./vss

# for linux (CI)
setup: clean
	curl -fsSLO $(VSS_RELEASE_URL)/vss_linux_amd64.tar.gz
	echo "$(VSS_SHA256_LINUX_AMD64)  vss_linux_amd64.tar.gz" | sha256sum -c -
	tar -xvf vss_linux_amd64.tar.gz
	chmod +x vss

# for macOS (Apple Silicon)
setup-mac: clean
	curl -fsSLO $(VSS_RELEASE_URL)/vss_darwin_arm64.tar.gz
	echo "$(VSS_SHA256_DARWIN_ARM64)  vss_darwin_arm64.tar.gz" | shasum -a 256 -c -
	tar -xvf vss_darwin_arm64.tar.gz
	chmod +x vss

# for Windows（make が cmd で動くので rm / sha256sum / unzip を使わず PowerShell で行う）
clean-win:
	powershell -NoProfile -Command "Remove-Item -Recurse -Force -ErrorAction SilentlyContinue vss_*, vss, vss.exe; exit 0"

setup-win: clean-win
	curl.exe -fsSLO $(VSS_RELEASE_URL)/vss_windows_amd64.zip
	powershell -NoProfile -Command "if ((Get-FileHash vss_windows_amd64.zip -Algorithm SHA256).Hash -ne '$(VSS_SHA256_WINDOWS_AMD64)') { Write-Error 'SHA256 mismatch: vss_windows_amd64.zip'; exit 1 }"
	powershell -NoProfile -Command "Expand-Archive -Force vss_windows_amd64.zip ."

build:
	./vss build

build-win:
	./vss.exe build

# http://localhost:8080 でプレビュー
serve:
	./vss serve

serve-win:
	./vss.exe serve
