# eNSP 基础命令（简单版）

记住：命令后面空一格，再跟参数。记不住就敲 `?` 看提示，按 `Tab` 补全。

## 进出和改名

```text
system-view        进系统视图：<Huawei> 变成 [Huawei]
quit               退回上一层
return             直接退回最外层 <Huawei>
sysname R1         改名字，后面跟新名字
save               保存配置，在 <Huawei> 里敲
```

## 文件操作

```text
pwd                看自己现在在哪个目录
dir                看当前目录有哪些文件
cd 目录名           进目录，后面跟目录名；cd .. 是回上一级
mkdir 目录名        新建目录，后面跟你想起的名字
rmdir 目录名        删空目录，后面跟要删的目录名（里面有文件删不掉）
more test.txt      看文件内容，后面跟文件名

copy 旧文件 新位置    复制。例：copy test.txt 目录名/test.txt
move 旧文件 新位置    移动。例：move test.txt 目录名/test.txt
rename 旧名 新名      改名。例：rename test.txt test2.txt
delete test.txt       删文件，进回收站
undelete test.txt     从回收站恢复文件
dir /all              连回收站里删掉的文件一起看
reset recycle-bin     清空回收站，删掉的文件再也恢复不了
```

一句话：**copy / move / rename 都是先旧后新。**

组合操作不用分三步，后面的新位置写新名字，一条就搞定：

```text
copy test.txt 目录名/new.txt    复制过去 + 改名，原文件还在
move test.txt 目录名/new.txt    移过去 + 改名，原位置没了
```

## 常用查看命令

排障先敲这几个，看状态而不是乱改：

```text
display version                  看设备型号和系统版本
display interface brief          看所有接口开没开、通没通
display ip interface brief       看接口 IP 和状态
display ip routing-table         看路由表，包会往哪走
display arp                      看 IP 对应的 MAC 地址
display mac-address              看交换机学到了哪些 MAC
display vlan                     看有哪些 VLAN、接口在哪个 VLAN
display current-configuration    看全部配置
display this                     只看当前这一层的配置
ping 对方IP                       测通不通
tracert 对方IP                    看包经过了哪些设备，卡在哪一跳
```

## 配 IP 和测试

```text
interface GigabitEthernet0/0/0   进接口，后面跟接口名
ip address 192.168.1.1 24        配 IP，后面跟 IP 和掩码（24 就是 255.255.255.0）
shutdown                         关闭接口
undo shutdown                    打开接口
undo ip address                  撤销刚才配的 IP（undo + 原命令 = 撤销）
display ip interface brief       看接口 IP 和开关状态
display current-configuration    看全部配置
display this                     只看当前这一层的配置
ping 192.168.1.2                 测通不通，后面跟对方 IP
tracert 192.168.1.2              看包经过了哪些设备
undo terminal monitor            关掉屏幕上乱弹的日志，在 <Huawei> 里敲
```

## 静态路由

在系统视图 `[AR1]` 里敲：

```text
ip route-static 目标网段/IP 掩码 下一跳地址
                └─要去哪  └─多大范围  └─先交给谁（邻居接口的 IP）
例：ip route-static 23.1.1.0 24 12.1.1.2
    意思：去 23.1.1.0/24 这个网段，先交给 12.1.1.2
undo ip route-static 23.1.1.0 24 12.1.1.2   撤销这条，后面参数照抄
display ip routing-table                     看路由表
ip route-static 0.0.0.0 0 下一跳地址          默认路由：不认识的网段全交给它
```

注意：去和回都要配。AR1 配了去 AR3 的，AR3 还要配回 AR1 的，不然 ping 发得出去回不来。

路由表里一个接口出现三条，是系统自动拆的：

```text
12.1.1.0/24     网段地址，代表整个网段
12.1.1.1/32     本机接口地址，/32 就是精确到这一台
12.1.1.255/32   广播地址，发到这里全网段都收到
```

## OSPF

先配环回口，当这台路由器的身份证：

```text
interface LoopBack 0        进环回口，后面跟编号
ip address 1.1.1.1 32       配环回地址，/32 就是精确到这一个
```

再开 OSPF，声明哪些接口参加：

```text
ospf 1 router-id 1.1.1.1    开 OSPF。1 是进程号（只在本机有效），后面跟身份证 ID
area 0                      进区域 0，后面跟区域号
network 12.1.1.0 0.0.0.255 声明网段。前面是网段/IP，后面是反掩码
network 1.1.1.1 0.0.0.0     环回口也要声明，反掩码写四个 0
display ospf peer           看邻居建好没有，状态 Full 就是成了
display ip routing-table    看学到的路由，协议写 OSPF 的就是它学来的
```

记住四件事：

- 进程号不用跟邻居一样，R1 写 `ospf 1`、R2 写 `ospf 2` 也能当邻居。
- ID 必须每台唯一，R1 用 1.1.1.1、R2 用 2.2.2.2，不能重。
- 区域号一条线两边必须一样。
- `network` 是匹配规则：反掩码里 0 是必须一样，255 是随便。所以 `12.1.1.0 0.0.0.255` 就是前三段是 12.1.1 的接口都参加；写接口 IP 也行，效果一样，写网段更标准。

OSPF 开着以后每 10 秒发一次 Hello 报平安，40 秒没收到邻居的 Hello 就判定对方掉线；路由变了马上通知，不用等。


## 交换机 VLAN

在系统视图里建 VLAN，再进接口分配：

```text
vlan 10                          建一个 VLAN，后面跟编号
vlan batch 10 20 30              一次建多个，后面跟一串编号
interface GigabitEthernet0/0/1   进接口，后面跟接口名
port link-type access            设成 access 口，接电脑用的
port default vlan 10             把这个口放进 VLAN 10，后面跟编号
port link-type trunk             设成 trunk 口，交换机之间互联用的
port trunk allow-pass vlan 10 20 放行 VLAN 10 和 20，后面跟编号
port trunk allow-pass vlan all   放行所有 VLAN
display vlan                     看 VLAN 和接口分配对不对
```

记住：access 口只属于一个 VLAN，trunk 口能同时走多个 VLAN。

## DHCP 自动分 IP

```text
dhcp enable                      先打开 DHCP 功能，在系统视图敲
ip pool pool1                    建地址池，后面跟池子名字（自己起）
network 192.168.1.0 mask 24      池子里分哪个网段，后面跟网段和掩码
gateway-list 192.168.1.1         发给电脑的网关，后面跟网关 IP
dns-list 8.8.8.8                 发给电脑的 DNS，后面跟 DNS 地址
quit                             退出地址池
interface GigabitEthernet0/0/0   进接电脑的接口
dhcp select global               让这个接口用上面那个地址池分 IP
display ip pool                  看地址池分出去多少、还剩多少
```

## ACL 和 NAT（学到再看）

ACL 是门禁名单，决定谁能过、谁不能过：

```text
acl 2000                                    建名单，后面跟编号
rule 5 permit source 192.168.1.0 0.0.0.255  允许这个网段/IP，后面跟网段/IP和反掩码
rule 10 deny source 192.168.2.0 0.0.0.255   禁止这个网段/IP
quit                                        退出名单
interface GigabitEthernet0/0/0              进要管的接口
traffic-filter inbound acl 2000             把名单挂在接口上，inbound 是管进来的
```

NAT 是让内网一堆电脑共用一个外网 IP 上网：

```text
acl 2000                         先建名单，圈出哪些内网网段能上网
rule 5 permit source 192.168.1.0 0.0.0.255
quit
interface GigabitEthernet0/0/1   进外网口（接运营商那个）
nat outbound 2000                开 NAT，后面跟名单编号
```

