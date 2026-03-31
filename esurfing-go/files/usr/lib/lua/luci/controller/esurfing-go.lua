module("luci.controller.esurfing-go", package.seeall)

local fs = require "nixio.fs"
local http = require "luci.http"
local dsp = require "luci.dispatcher"
local util = require "luci.util"
local sys = require "luci.sys"

local CORE_PATH = "/usr/bin/Esurfing-go"
local CORE_PATH_LEGACY = "/usr/bin/esurfing-go"
local RELEASE_BASE_URL = "https://github.com/DreamwareN/Esurfing-go/releases/download/25.10.27/Esurfing-go-linux-"

local ARCH_WHITELIST = {
	amd64 = true,
	arm = true,
	arm64 = true,
	mips = true,
	mips64 = true,
	mips64le = true,
	mipsle = true,
	riscv64 = true
}

local function is_xhr_request()
	return http.formvalue("xhr") == "1"
end

local function respond_result(ok, msg)
	if is_xhr_request() then
		http.status(ok and 200 or 400, ok and "OK" or "Bad Request")
		http.prepare_content("text/plain; charset=utf-8")
		http.write((ok and "OK:" or "ERR:") .. (msg or ""))
		return
	end

	redirect_with_result(ok, msg)
end

local function redirect_with_result(ok, msg)
	local base = dsp.build_url("admin", "services", "esurfing-go")
	local key = ok and "core_msg" or "core_err"
	http.redirect(base .. "?" .. key .. "=" .. util.urlencode(msg or ""))
end

local function ensure_legacy_link()
	sys.call("ln -sf " .. util.shellquote(CORE_PATH) .. " " .. util.shellquote(CORE_PATH_LEGACY) .. " >/dev/null 2>&1")
end

local function install_core_file(tmp_path)
	if not fs.access(tmp_path) then
		return false, "核心文件不存在"
	end

	if (fs.stat(tmp_path, "size") or 0) <= 0 then
		fs.remove(tmp_path)
		return false, "核心文件为空"
	end

	if sys.call("chmod 755 " .. util.shellquote(tmp_path)) ~= 0 then
		fs.remove(tmp_path)
		return false, "核心文件不可执行"
	end

	if sys.call("mv -f " .. util.shellquote(tmp_path) .. " " .. util.shellquote(CORE_PATH)) ~= 0 then
		fs.remove(tmp_path)
		return false, "安装核心失败"
	end

	ensure_legacy_link()

	return true, "核心已更新为 /usr/bin/Esurfing-go"
end

function index()
	if not nixio.fs.access("/etc/config/esurfing-go") then
		return
	end

	entry({"admin", "services", "esurfing-go"}, cbi("esurfing-go"), _("Esurfing-go"), 60).dependent = true
	entry({"admin", "services", "esurfing-go", "download_core"}, call("action_download_core")).leaf = true
	entry({"admin", "services", "esurfing-go", "upload_core"}, call("action_upload_core")).leaf = true
end

function action_download_core()
	local arch = http.formvalue("arch") or ""

	if not ARCH_WHITELIST[arch] then
		respond_result(false, "不支持的架构: " .. arch)
		return
	end

	local url = RELEASE_BASE_URL .. arch
	local tmp_file = "/tmp/Esurfing-go.download"
	local q_tmp = util.shellquote(tmp_file)
	local q_url = util.shellquote(url)

	local cmd = "rm -f " .. q_tmp ..
		"; (command -v uclient-fetch >/dev/null 2>&1 && uclient-fetch -qO " .. q_tmp .. " " .. q_url ..
		") || wget -qO " .. q_tmp .. " " .. q_url

	if sys.call(cmd) ~= 0 then
		fs.remove(tmp_file)
		respond_result(false, "下载失败，请检查网络或 URL")
		return
	end

	local ok, msg = install_core_file(tmp_file)
	respond_result(ok, msg)
end

function action_upload_core()
	local tmp_file = "/tmp/Esurfing-go.upload"
	local uploaded = false
	local fp = nil

	fs.remove(tmp_file)

	http.setfilehandler(function(meta, chunk, eof)
		if not fp and meta and meta.name == "core_file" then
			fp = io.open(tmp_file, "w")
		end

		if fp and chunk then
			fp:write(chunk)
		end

		if fp and eof then
			fp:close()
			uploaded = true
		end
	end)

	http.formvalue("core_file")

	if not uploaded then
		respond_result(false, "未检测到上传文件")
		return
	end

	local ok, msg = install_core_file(tmp_file)
	respond_result(ok, msg)
end
