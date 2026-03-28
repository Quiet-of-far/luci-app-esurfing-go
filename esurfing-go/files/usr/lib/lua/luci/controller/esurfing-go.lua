module("luci.controller.esurfing-go", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/esurfing-go") then
		return
	end

	entry({"admin", "services", "esurfing-go"}, cbi("esurfing-go"), _("校园网认证"), 60).dependent = true
end
