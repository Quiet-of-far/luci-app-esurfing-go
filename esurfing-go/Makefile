include $(TOPDIR)/rules.mk

PKG_NAME:=esurfing-go
PKG_VERSION:=25.11.4
PKG_RELEASE:=1
PKGARCH:=x86_64

include $(INCLUDE_DIR)/package.mk

define Package/esurfing-go
  SECTION:=net
  CATEGORY:=Network
	TITLE:=Esurfing campus authentication client
	DEPENDS:=+libc +libubox +luci-base +luci-compat +rpcd +rpcd-mod-file
endef

define Package/esurfing-go/description
 A prebuilt China Telecom campus authentication client with OpenWrt UCI integration.
endef

define Build/Compile
endef

define Package/esurfing-go/conffiles
/etc/config/esurfing-go
endef

define Package/esurfing-go/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./files/usr/bin/esurfing-go $(1)/usr/bin/esurfing-go
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./files/etc/config/esurfing-go $(1)/etc/config/esurfing-go
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/etc/init.d/esurfing-go $(1)/etc/init.d/esurfing-go
	$(INSTALL_DIR) $(1)/usr/share/esurfing-go
	$(INSTALL_BIN) ./files/usr/share/esurfing-go/gen_config.sh $(1)/usr/share/esurfing-go/gen_config.sh
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/controller
	$(INSTALL_DATA) ./files/usr/lib/lua/luci/controller/esurfing-go.lua $(1)/usr/lib/lua/luci/controller/esurfing-go.lua
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/model/cbi
	$(INSTALL_DATA) ./files/usr/lib/lua/luci/model/cbi/esurfing-go.lua $(1)/usr/lib/lua/luci/model/cbi/esurfing-go.lua
	$(INSTALL_DIR) $(1)/usr/share/rpcd/acl.d
	$(INSTALL_DATA) ./files/usr/share/rpcd/acl.d/luci-app-esurfing-go.json $(1)/usr/share/rpcd/acl.d/luci-app-esurfing-go.json
endef

define Package/esurfing-go/postinst
#!/bin/sh
if [ -z "$$IPKG_INSTROOT" ]; then
	/etc/init.d/esurfing-go enable >/dev/null 2>&1 || true
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd restart >/dev/null 2>&1 || true
	/etc/init.d/uhttpd restart >/dev/null 2>&1 || true
fi
exit 0
endef

$(eval $(call BuildPackage,esurfing-go))
