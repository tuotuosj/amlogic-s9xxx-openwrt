#!/bin/bash
#========================================================================================================================
# https://github.com/ophub/amlogic-s9xxx-openwrt
# Description: Automatically Build OpenWrt
# Function: DIY script (Before updating feeds)
# N1 精简版定制：中文 + AdGuard Home + SmartDNS + PassWall
#========================================================================================================================

# 本方案全部使用 ImmortalWrt 官方源自带的包，无需添加第三方 feed。
# （luci-app-passwall / luci-app-smartdns / luci-app-adguardhome 官方源均已包含）
# 如需扩展可在此添加，例如：
# sed -i '$a src-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall.git;main' feeds.conf.default
