local sys = require "luci.sys"
local uci = require "luci.model.uci".cursor()
local fs = require "nixio.fs"
local http = require "luci.http"
local dsp = require "luci.dispatcher"
local util = require "luci.util"

local desc = translate("Make your network great again!")
local core_msg = http.formvalue("core_msg")
local core_err = http.formvalue("core_err")

if core_msg and #core_msg > 0 then
	desc = desc .. "<br /><span style=\"color:#1a7f37;\">" .. util.pcdata(core_msg) .. "</span>"
end

if core_err and #core_err > 0 then
	desc = desc .. "<br /><span style=\"color:#c52828;\">" .. util.pcdata(core_err) .. "</span>"
end

m = Map("esurfing-go", translate("Esurfing-go"), desc)
m.description = desc

function m.on_after_commit(self)
	local enabled = uci:get("esurfing-go", "main", "enabled")

	if enabled == "1" then
		sys.call("/etc/init.d/esurfing-go enable >/dev/null 2>&1")
		sys.call("/etc/init.d/esurfing-go restart >/dev/null 2>&1")
	else
		sys.call("/etc/init.d/esurfing-go stop >/dev/null 2>&1")
		sys.call("/etc/init.d/esurfing-go disable >/dev/null 2>&1")
	end
end

service = m:section(NamedSection, "main", "service", translate("服务设置"))
service.anonymous = true

enabled = service:option(Flag, "enabled", translate("启用服务"))
enabled.rmempty = false
enabled.default = enabled.disabled

check_interval = service:option(Value, "check_interval", translate("默认检测间隔(ms)"))
check_interval.datatype = "uinteger"
check_interval.default = "10000"
check_interval.placeholder = "10000"

retry_interval = service:option(Value, "retry_interval", translate("默认重试间隔(ms)"))
retry_interval.datatype = "integer"
retry_interval.default = "10000"
retry_interval.placeholder = "10000"

core_status = service:option(DummyValue, "_core_status", translate("核心状态"))
core_status.rawhtml = true
function core_status.cfgvalue()
	if fs.access("/usr/bin/Esurfing-go") then
		return "<span style=\"color:#1a7f37;\">/usr/bin/Esurfing-go 已就绪</span>"
	end

	return "<span style=\"color:#c52828;\">未检测到 /usr/bin/Esurfing-go，请先下载或上传核心</span>"
end

core_manager = service:option(DummyValue, "_core_manager", translate("核心管理"))
core_manager.rawhtml = true
function core_manager.cfgvalue()
	local download_url = dsp.build_url("admin", "services", "esurfing-go", "download_core")
	local upload_url = dsp.build_url("admin", "services", "esurfing-go", "upload_core")

	return [[
<div>
	<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;">
		<label for="esg-core-arch">]] .. util.pcdata(translate("架构")) .. [[:</label>
		<select id="esg-core-arch">
			<option value="amd64">amd64</option>
			<option value="arm">arm</option>
			<option value="arm64">arm64</option>
			<option value="mips">mips</option>
			<option value="mips64">mips64</option>
			<option value="mips64le">mips64le</option>
			<option value="mipsle">mipsle</option>
			<option value="riscv64">riscv64</option>
		</select>
		<button type="button" class="cbi-button cbi-button-apply" id="esg-download-btn">]] .. util.pcdata(translate("在线下载核心")) .. [[</button>
	</div>

	<div style="margin-top:10px;display:flex;flex-wrap:wrap;gap:8px;align-items:center;">
		<input type="file" id="esg-core-file" />
		<button type="button" class="cbi-button cbi-button-apply" id="esg-upload-btn">]] .. util.pcdata(translate("上传并安装核心")) .. [[</button>
	</div>

	<div class="cbi-value-description" style="margin-top:6px;">
		]] .. util.pcdata(translate("上传或下载成功后，核心会自动重命名为 /usr/bin/Esurfing-go")) .. [[
	</div>
	<div id="esg-core-result" class="cbi-value-description" style="margin-top:6px;"></div>
</div>

<script type="text/javascript">
(function() {
	var resultNode = document.getElementById("esg-core-result");
	var downloadBtn = document.getElementById("esg-download-btn");
	var uploadBtn = document.getElementById("esg-upload-btn");
	var archNode = document.getElementById("esg-core-arch");
	var fileNode = document.getElementById("esg-core-file");
	var downloadUrl = "]] .. util.pcdata(download_url) .. [[";
	var uploadUrl = "]] .. util.pcdata(upload_url) .. [[";

	function setResult(ok, text) {
		if (!resultNode) return;
		resultNode.style.color = ok ? "#1a7f37" : "#c52828";
		resultNode.textContent = text || "";
	}

	function parseResponseText(text) {
		if (!text) return { ok: false, msg: "返回为空" };
		if (text.indexOf("OK:") === 0) return { ok: true, msg: text.substring(3) };
		if (text.indexOf("ERR:") === 0) return { ok: false, msg: text.substring(4) };
		return { ok: false, msg: text };
	}

	function refreshSoon() {
		window.setTimeout(function() {
			window.location.reload();
		}, 900);
	}

	if (downloadBtn) {
		downloadBtn.addEventListener("click", function() {
			var arch = archNode ? archNode.value : "amd64";
			setResult(true, "]] .. util.pcdata(translate("正在下载并安装核心，请稍候...")) .. [[");
			fetch(downloadUrl + "?arch=" + encodeURIComponent(arch) + "&xhr=1", {
				method: "GET",
				credentials: "same-origin"
			}).then(function(resp) {
				return resp.text();
			}).then(function(text) {
				var out = parseResponseText(text);
				setResult(out.ok, out.msg);
				if (out.ok) refreshSoon();
			}).catch(function(err) {
				setResult(false, err && err.message ? err.message : "请求失败");
			});
		});
	}

	if (uploadBtn) {
		uploadBtn.addEventListener("click", function() {
			if (!fileNode || !fileNode.files || !fileNode.files.length) {
				setResult(false, "]] .. util.pcdata(translate("请选择一个文件")) .. [[");
				return;
			}

			var fd = new FormData();
			fd.append("xhr", "1");
			fd.append("core_file", fileNode.files[0]);

			setResult(true, "]] .. util.pcdata(translate("正在上传并安装核心，请稍候...")) .. [[");
			fetch(uploadUrl, {
				method: "POST",
				credentials: "same-origin",
				body: fd
			}).then(function(resp) {
				return resp.text();
			}).then(function(text) {
				var out = parseResponseText(text);
				setResult(out.ok, out.msg);
				if (out.ok) refreshSoon();
			}).catch(function(err) {
				setResult(false, err && err.message ? err.message : "请求失败");
			});
		});
	}
})();
</script>
]]
end

accounts = m:section(TypedSection, "account", translate("账号列表"), translate("可添加一/多个认证账号。留空即使用上方默认值"))
accounts.addremove = true
accounts.anonymous = true
accounts.template = "cbi/tblsection"

account_enabled = accounts:option(Flag, "enabled", translate("启用"))
account_enabled.default = account_enabled.enabled
account_enabled.rmempty = false

username = accounts:option(Value, "username", translate("用户名"))
username.rmempty = false

password = accounts:option(Value, "password", translate("密码"))
password.password = true
password.rmempty = false

bind_interface = accounts:option(Value, "bind_interface", translate("绑定网卡"))
bind_interface.placeholder = "wan"

dns_address = accounts:option(Value, "dns_address", translate("DNS 地址"))
dns_address.placeholder = "119.29.29.29:53"

a_check_interval = accounts:option(Value, "check_interval", translate("检测间隔覆盖值(ms)"))
a_check_interval.datatype = "uinteger"
a_check_interval.placeholder = translate("留空则使用默认值")

a_retry_interval = accounts:option(Value, "retry_interval", translate("重试间隔覆盖值(ms)"))
a_retry_interval.datatype = "integer"
a_retry_interval.placeholder = translate("留空则使用默认值")

restart = service:option(Button, "_restart", translate("重启服务"))
restart.inputstyle = "apply"
function restart.write()
	sys.call("/etc/init.d/esurfing-go restart >/dev/null 2>&1")
end

stop = service:option(Button, "_stop", translate("停止服务"))
stop.inputstyle = "reset"
function stop.write()
	sys.call("/etc/init.d/esurfing-go stop >/dev/null 2>&1")
end

return m
