local sys = require "luci.sys"
local uci = require "luci.model.uci".cursor()

m = Map("esurfing-go", translate("校园网认证"), translate("配置电信校园网认证账号，并自动生成运行配置。"))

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

check_interval = service:option(Value, "check_interval", translate("默认检测间隔（毫秒）"))
check_interval.datatype = "uinteger"
check_interval.default = "10000"
check_interval.placeholder = "10000"

retry_interval = service:option(Value, "retry_interval", translate("默认重试间隔（毫秒）"))
retry_interval.datatype = "integer"
retry_interval.default = "10000"
retry_interval.placeholder = "10000"

accounts = m:section(TypedSection, "account", translate("账号列表"), translate("可添加一个或多个认证账号。账号中的间隔项留空时，将使用上方全局默认值。"))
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

a_check_interval = accounts:option(Value, "check_interval", translate("检测间隔覆盖值（毫秒）"))
a_check_interval.datatype = "uinteger"
a_check_interval.placeholder = translate("留空则使用全局默认值")

a_retry_interval = accounts:option(Value, "retry_interval", translate("重试间隔覆盖值（毫秒）"))
a_retry_interval.datatype = "integer"
a_retry_interval.placeholder = translate("留空则使用全局默认值")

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
