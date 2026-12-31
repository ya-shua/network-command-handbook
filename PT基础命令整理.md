# PT 基础命令（简单版）

思科命令，跟 eNSP 华为版一一对应，顺序一样。记不住就敲 `?` 看提示，按 `Tab` 补全。

记住：PT 里掩码必须写点分形式 `255.255.255.0`，不能只写 `24`；撤销命令前面加 `no`，对应华为的 `undo`。

## 进出和改名

```text
enable                 进特权模式：Router> 变成 Router#
configure terminal     进全局配置：Router# 变成 Router(config)#
exit                   退回上一层
end                    直接退回 Router#
hostname R1            改名字，后面跟新名字
write                  保存配置，在 Router# 里敲
```


## 常用查看命令

排障先敲这几个，看状态而不是乱改：

```text
show version                 看设备型号和系统版本
show ip interface brief      看接口 IP 和开关状态
show interfaces status       看交换机接口通没通、在哪个 VLAN
show ip route                看路由表，包会往哪走
show arp                     看 IP 对应的 MAC 地址
show mac address-table       看交换机学到了哪些 MAC
show vlan brief              看有哪些 VLAN、接口在哪个 VLAN
show running-config          看当前全部配置
show startup-config          看保存的启动配置
ping 对方IP                   测通不通
traceroute 对方IP             看包经过了哪些设备，卡在哪一跳
```

## 配 IP 和测试

```text
interface gigabitEthernet0/0       进接口，后面跟接口名
ip address 192.168.1.1 255.255.255.0   配 IP，后面跟 IP 和掩码（必须点分）
no shutdown                        打开接口（思科接口默认是关的）
shutdown                           关闭接口
no ip address                      撤销刚才配的 IP（no + 原命令 = 撤销）
description 接财务部                给接口写备注，后面跟说明文字
ping 192.168.1.2                   测通不通，后面跟对方 IP
traceroute 192.168.1.2             看包经过了哪些设备
logging synchronous                日志别打断你敲的命令，在配置模式敲
```

## 静态路由

在全局配置 `Router(config)#` 里敲：

```text
ip route 目标网段/IP 掩码 下一跳地址
         └─要去哪    └─多大范围  └─先交给谁（邻居接口的 IP）
例：ip route 23.1.1.0 255.255.255.0 12.1.1.2
    意思：去 23.1.1.0/24 这个网段，先交给 12.1.1.2
no ip route 23.1.1.0 255.255.255.0 12.1.1.2   撤销这条，后面参数照抄
show ip route                                 看路由表
ip route 0.0.0.0 0.0.0.0 下一跳地址            默认路由：不认识的网段全交给它
```

注意：去和回都要配。R1 配了去 R3 的，R3 还要配回 R1 的，不然 ping 发得出去回不来。

## OSPF

先配环回口，当这台路由器的身份证：

```text
interface loopback0                 进环回口，后面跟编号
ip address 1.1.1.1 255.255.255.255  配环回地址，掩码四个 255
```

再开 OSPF，声明哪些接口参加：

```text
router ospf 1                       开 OSPF，1 是进程号（只在本机有效）
router-id 1.1.1.1                   设身份证 ID，后面跟环回地址
network 12.1.1.0 0.0.0.255 area 0   声明网段/IP，后面跟反掩码和区域号
network 1.1.1.1 0.0.0.0 area 0      环回口也要声明，反掩码写四个 0
show ip ospf neighbor               看邻居建好没有，状态 FULL 就是成了
show ip route                       看学到的路由，前面标 O 的就是 OSPF 学来的
```

记住四件事，跟华为版一样：

- 进程号不用跟邻居一样，R1 写 `router ospf 1`、R2 写 `router ospf 2` 也能当邻居。
- ID 必须每台唯一，R1 用 1.1.1.1、R2 用 2.2.2.2，不能重。
- 区域号一条线两边必须一样。
- `network` 是匹配规则：反掩码里 0 是必须一样，255 是随便。所以 `12.1.1.0 0.0.0.255` 就是前三段是 12.1.1 的接口都参加；写接口 IP 也行，效果一样，写网段更标准。

OSPF 开着以后每 10 秒发一次 Hello 报平安，40 秒没收到邻居的 Hello 就判定对方掉线；路由变了马上通知，不用等。

## 交换机 VLAN

在全局配置里建 VLAN，再进接口分配：

```text
vlan 10                            建一个 VLAN，后面跟编号
name 财务部                         给 VLAN 起名字，后面跟名字
interface gigabitEthernet0/1       进接口，后面跟接口名
switchport mode access             设成 access 口，接电脑用的
switchport access vlan 10          把这个口放进 VLAN 10，后面跟编号
switchport mode trunk              设成 trunk 口，交换机之间互联用的
switchport trunk allowed vlan 10,20   放行 VLAN 10 和 20，后面跟编号
switchport trunk allowed vlan all     放行所有 VLAN
show vlan brief                    看 VLAN 和接口分配对不对
```

记住：access 口只属于一个 VLAN，trunk 口能同时走多个 VLAN。

## DHCP 自动分 IP

```text
service dhcp                       先打开 DHCP 功能
ip dhcp pool pool1                 建地址池，后面跟池子名字（自己起）
network 192.168.1.0 255.255.255.0  池子里分哪个网段，后面跟网段和掩码
default-router 192.168.1.1         发给电脑的网关，后面跟网关 IP
dns-server 8.8.8.8                 发给电脑的 DNS，后面跟 DNS 地址
exit                               退出地址池
show ip dhcp binding               看地址分给了谁
```

电脑那边在接口上敲 `ip address dhcp` 就是自动拿 IP。

## ACL 和 NAT（学到再看）

ACL 是门禁名单，决定谁能过、谁不能过：

```text
access-list 1 permit 192.168.1.0 0.0.0.255   允许这个网段/IP，后面跟网段/IP和反掩码
access-list 1 deny 192.168.2.0 0.0.0.255     禁止这个网段/IP
interface gigabitEthernet0/0                 进要管的接口
ip access-group 1 in                         把名单挂在接口上，in 是管进来的
```

NAT 是让内网一堆电脑共用一个外网 IP 上网：

```text
access-list 1 permit 192.168.1.0 0.0.0.255   先建名单，圈出哪些内网网段能上网
interface gigabitEthernet0/0                 进内网口
ip nat inside                                标记这是内网口
interface gigabitEthernet0/1                 进外网口（接运营商那个）
ip nat outside                               标记这是外网口
ip nat inside source list 1 interface gigabitEthernet0/1 overload
                                             开 NAT，名单 1 的网段共用外网口 IP
```
