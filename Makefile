# VSS のバージョンは固定する（latest だと破壊的変更がそのまま本番に入るため）
# 上げるときは VSS_VERSION と VSS_SHA256_* を一緒に更新する
# （ハッシュは gh api repos/veltiosoft/vss/releases/tags/<版> -q '.assets[] | "\(.name) \(.digest)"' で見られる）
VSS_VERSION ?= v2026.12.0
VSS_RELEASE_URL = https://github.com/veltiosoft/vss/releases/download/$(VSS_VERSION)
VSS_SHA256_LINUX_AMD64 ?= 778603a07120eabcad5c219eba278dddf2ed616239d446d58137d170be5eb31c
VSS_SHA256_DARWIN_ARM64 ?= deb22efe0733cd70333216c220ccb4994055f077b8f2f58f34c13ff2064a60ff
VSS_SHA256_WINDOWS_AMD64 ?= 42877abc2a0b803b81d26d3fad5301ebf2629c66a660b6315a4898b7eb0f64d4

.PHONY: clean clean-win setup setup-mac setup-win build build-win serve serve-win

clean:
	rm -rf ./vss_* ./vss

# 2026.x のアーカイブには vss 本体のほかに LICENSE と THIRD_PARTY_NOTICES.md も入っている。
# ルートに展開すると THIRD_PARTY_NOTICES.md がページとして公開されるので、本体だけ取り出す

# for linux (CI)
setup: clean
	curl -fsSLO $(VSS_RELEASE_URL)/vss_linux_amd64.tar.gz
	echo "$(VSS_SHA256_LINUX_AMD64)  vss_linux_amd64.tar.gz" | sha256sum -c -
	tar -xvf vss_linux_amd64.tar.gz vss
	chmod +x vss

# for macOS (Apple Silicon)
setup-mac: clean
	curl -fsSLO $(VSS_RELEASE_URL)/vss_darwin_arm64.tar.gz
	echo "$(VSS_SHA256_DARWIN_ARM64)  vss_darwin_arm64.tar.gz" | shasum -a 256 -c -
	tar -xvf vss_darwin_arm64.tar.gz vss
	chmod +x vss

# for Windows（make が cmd で動くので rm / sha256sum / unzip を使わず PowerShell で行う）
clean-win:
	powershell -NoProfile -Command "Remove-Item -Recurse -Force -ErrorAction SilentlyContinue vss_*, vss, vss.exe; exit 0"

setup-win: clean-win
	curl.exe -fsSLO $(VSS_RELEASE_URL)/vss_windows_amd64.zip
	powershell -NoProfile -Command "if ((Get-FileHash vss_windows_amd64.zip -Algorithm SHA256).Hash -ne '$(VSS_SHA256_WINDOWS_AMD64)') { Write-Error 'SHA256 mismatch: vss_windows_amd64.zip'; exit 1 }"
	powershell -NoProfile -Command "Expand-Archive -Force vss_windows_amd64.zip vss_tmp; Move-Item -Force vss_tmp/vss.exe .; Remove-Item -Recurse -Force vss_tmp"

build:
	./vss build

build-win:
	./vss.exe build

# http://localhost:8080 でプレビュー
serve:
	./vss serve

serve-win:
	./vss.exe serve
