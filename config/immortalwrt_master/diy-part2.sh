#!/bin/bash
#========================================================================================================================
# https://github.com/ophub/amlogic-s9xxx-openwrt
# Description: Automatically Build OpenWrt
# Function: DIY script (After updating feeds)
# N1 精简版定制：中文 + AdGuard Home + SmartDNS + PassWall
#========================================================================================================================

# ------------------------------- 基础设置（保留官方默认逻辑） -------------------------------
default_ip="192.168.1.1"
ip_regex="^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$"
[[ -n "${1}" && "${1}" != "${default_ip}" && "${1}" =~ ${ip_regex} ]] && {
    echo "Modify default IP address to: ${1}"
    sed -i "/lan) ipad=\${ipaddr:-/s/\${ipaddr:-\"[^\"]*\"}/\${ipaddr:-\"${1}\"}/" package/base-files/*/bin/config_generate
}

# root 默认密码设为 password
sed -i 's/root:::0:99999:7:::/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.::0:99999:7:::/g' package/base-files/files/etc/shadow

# 系统标识
sed -i "s|DISTRIB_REVISION='.*'|DISTRIB_REVISION='R$(date +%Y.%m.%d)'|g" package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEREPO='github.com/immortalwrt/immortalwrt'" >>package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCECODE='immortalwrt'" >>package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEBRANCH='master'" >>package/base-files/files/etc/openwrt_release

# ccache 加速（保留官方默认逻辑）
sed -i '/CONFIG_DEVEL/d' .config
sed -i '/CONFIG_CCACHE/d' .config
if [[ "${2}" == "true" ]]; then
    echo "CONFIG_DEVEL=y" >>.config
    echo "CONFIG_CCACHE=y" >>.config
    echo 'CONFIG_CCACHE_DIR="$(TOPDIR)/.ccache"' >>.config
else
    echo '# CONFIG_DEVEL is not set' >>.config
    echo "# CONFIG_CCACHE is not set" >>.config
    echo 'CONFIG_CCACHE_DIR=""' >>.config
fi

# ------------------------------- N1 精简版定制 -------------------------------

# 中文语言包显式选中（避免个别分支缺翻译导致界面半英文）
for i in luci-i18n-base-zh-cn luci-i18n-adguardhome-zh-cn luci-i18n-smartdns-zh-cn luci-i18n-passwall-zh-cn; do
    if grep -q "CONFIG_PACKAGE_${i}" .config 2>/dev/null; then
        sed -i "s/^# CONFIG_PACKAGE_${i} is not set/CONFIG_PACKAGE_${i}=y/" .config
    else
        echo "CONFIG_PACKAGE_${i}=y" >>.config
    fi
done

# 默认语言设为简体中文（首次启动即为中文界面）
mkdir -p files/etc/config
cat > files/etc/config/luci <<'EOF'
config core 'main'
	option lang 'zh_cn'

config internal 'language'
	option 'zh_cn' '简体中文 (Simplified Chinese)'
EOF

# 添加 luci-app-amlogic（晶晨宝盒：安装/升级固件到 eMMC，N1 必备）
rm -rf package/luci-app-amlogic
git clone -b main https://github.com/ophub/luci-app-amlogic.git package/luci-app-amlogic
