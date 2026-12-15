**Вариант:** 1.4  
**Код:** TS-14  
**Компания:** TechStore / Магазин №4  

## Схема и адресный план

| Устройство / интерфейс | IP / маска | Шлюз | VLAN / порт |
| :--- | :--- | :--- | :--- |
| `PC-CASH` (`Fa0`) | `10.14.10.10/24` | `10.14.10.1` | `VLAN 10` / `SW1 Fa0/1` (`access`) |
| `PC-ADMIN` (`Fa0`) | `10.14.20.10/24` | `10.14.20.1` | `VLAN 20` / `SW1 Fa0/3` (`access`) |
| `SRV` (`Fa0`) | `10.14.30.10/24` | `10.14.30.1` | `VLAN 30` / `SW1 Fa0/5` (`access`) |
| `R1` (`Gi0/0.10`) | `10.14.10.1/24` | - | `VLAN 10` (`dot1Q 10`), `ACL: S2_CASH` |
| `R1` (`Gi0/0.20`) | `10.14.20.1/24` | - | `VLAN 20` (`dot1Q 20`), `ACL: S2_ADMIN` |
| `R1` (`Gi0/0.30`) | `10.14.30.1/24` | - | `VLAN 30` (`dot1Q 30`) |
| `SW1` (`Gi0/1`) ↔ `R1` (`Gi0/0`) | - | - | `Trunk 802.1Q` (`VLAN 10, 20, 30`) |

## Настройка

* **VLAN и порты доступа (`SW1`):** созданы `VLAN 10, 20, 30`. Порты `Fa0/1`, `Fa0/3`, `Fa0/5` переведены в режим `switchport mode access` и назначены в соответствующие VLAN.
* **Trunk (`SW1 Gi0/1 ↔ R1 Gi0/0`):** порт `SW1 Gi0/1` настроен в режиме `switchport mode trunk` (инкапсуляция `802.1Q`, разрешены `VLAN 10, 20, 30`).
* **Маршрутизация (`R1`):** на физическом интерфейсе `Gi0/0` подняты интерфейсы `Gi0/0.10`, `Gi0/0.20`, `Gi0/0.30` с инкапсуляцией `encapsulation dot1Q` и IP-адресами шлюзов подсетей `10.14.10.0/24`, `10.14.20.0/24`, `10.14.30.0/24`. На сервере `SRV` включена служба `HTTP`.
* **Фильтрация трафика (`ACL`):**
  * **`S2_CASH`** применён на вход `Gi0/0.10` (`VLAN 10`): разрешает `HTTP` (`tcp eq 80`) от `10.14.10.0/24` к `10.14.30.10`, запрещает остальной IP-трафик (включая `ping`) к серверной подсети `10.14.30.0/24` и к сети `10.14.20.0/24`; собственный шлюз `10.14.10.1` остаётся доступен.
  * **`S2_ADMIN`** применён на вход `Gi0/0.20` (`VLAN 20`): разрешает `HTTP` (`tcp eq 80`) и `ping` от `10.14.20.0/24` к `10.14.30.10`, запрещает прочий IP-трафик к остальной серверной подсети `10.14.30.0/24` и к сети `10.14.10.0/24`; собственный шлюз `10.14.20.1` остаётся доступен.

 ## Проверки

| Источник | Назначение | Проверка | До ACL | После ACL |
| :--- | :--- | :--- | :--- | :--- |
| `PC-CASH` (`10.14.10.10`) | Шлюз (`10.14.10.1`) | `ping` | Успех | Успех |
| `PC-ADMIN` (`10.14.20.10`) | Шлюз (`10.14.20.1`) | `ping` | Успех | Успех |
| `SRV` (`10.14.30.10`) | Шлюз (`10.14.30.1`) | `ping` | Успех | Успех |
| `PC-CASH` (`10.14.10.10`) | `SRV` (`10.14.30.10`) | `HTTP` (`80`) | Успех | Успех |
| `PC-CASH` (`10.14.10.10`) | `SRV` (`10.14.30.10`) | `ping` | Успех | Отказ |
| `PC-ADMIN` (`10.14.20.10`) | `SRV` (`10.14.30.10`) | `HTTP` (`80`) | Успех | Успех |
| `PC-ADMIN` (`10.14.20.10`) | `SRV` (`10.14.30.10`) | `ping` | Успех | Успех |
| `PC-CASH` (`10.14.10.10`) | `PC-ADMIN` (`10.14.20.10`) | `ping` | Успех | Отказ |
| `PC-ADMIN` (`10.14.20.10`) | `PC-CASH` (`10.14.10.10`) | `ping` | Успех | Отказ |

 ## Фактический вывод

```text
Switch#show vlan brief

VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    Fa0/2, Fa0/4, Fa0/6, Fa0/7
                                                Fa0/8, Fa0/9, Fa0/10, Fa0/11
                                                Fa0/12, Fa0/13, Fa0/14, Fa0/15
                                                Fa0/16, Fa0/17, Fa0/18, Fa0/19
                                                Fa0/20, Fa0/21, Fa0/22, Fa0/23
                                                Fa0/24, Gig0/1, Gig0/2
10   CASH                             active    Fa0/1
20   ADMIN                            active    Fa0/3
30   SERVER                           active    Fa0/5
```

```text
Switch#show interfaces trunk

Port        Mode         Encapsulation  Status        Native vlan
Gig0/1      on           802.1q         trunking      1

Port        Vlans allowed on trunk
Gig0/1      10,20,30

Port        Vlans allowed and active in management domain
Gig0/1      10,20,30

Port        Vlans in spanning tree forwarding state and not pruned
Gig0/1      10,20,30
```

```text
Router#show ip interface brief

Interface              IP-Address      OK? Method Status                Protocol
GigabitEthernet0/0     unassigned      YES unset  up                    up
GigabitEthernet0/0.10  10.14.10.1      YES manual up                    up
GigabitEthernet0/0.20  10.14.20.1      YES manual up                    up
GigabitEthernet0/0.30  10.14.30.1      YES manual up                    up
GigabitEthernet0/1     unassigned      YES unset  administratively down down
Vlan1                  unassigned      YES unset  administratively down down
```

```text
Router#show ip route

...
Gateway of last resort is not set

      10.0.0.0/8 is variably subnetted, 6 subnets, 2 masks
C        10.14.10.0/24 is directly connected, GigabitEthernet0/0.10
L        10.14.10.1/32 is directly connected, GigabitEthernet0/0.10
C        10.14.20.0/24 is directly connected, GigabitEthernet0/0.20
L        10.14.20.1/32 is directly connected, GigabitEthernet0/0.20
C        10.14.30.0/24 is directly connected, GigabitEthernet0/0.30
L        10.14.30.1/32 is directly connected, GigabitEthernet0/0.30
```

```text
Router#show access-lists

Extended IP access list S2_CASH
    10 permit tcp 10.14.10.0 0.0.0.255 host 10.14.30.10 eq www
    20 deny ip 10.14.10.0 0.0.0.255 10.14.30.0 0.0.0.255
    30 deny ip 10.14.10.0 0.0.0.255 10.14.20.0 0.0.0.255
    40 permit ip any any
Extended IP access list S2_ADMIN
    10 permit ip 10.14.20.0 0.0.0.255 host 10.14.30.10
    20 deny ip 10.14.20.0 0.0.0.255 10.14.30.0 0.0.0.255
    30 deny ip 10.14.20.0 0.0.0.255 10.14.10.0 0.0.0.255
    40 permit ip any any
```

```text
Router#show ip interface g0/0.10

GigabitEthernet0/0.10 is up, line protocol is up (connected)
  Internet address is 10.14.10.1/24
  Broadcast address is 255.255.255.255
  Address determined by setup command
  MTU is 1500 bytes
  Helper address is not set
  Directed broadcast forwarding is disabled
  Outgoing access list is not set
  Inbound  access list is S2_CASH
  ...
```

```text
Router#show ip interface g0/0.20

GigabitEthernet0/0.20 is up, line protocol is up (connected)
  Internet address is 10.14.20.1/24
  Broadcast address is 255.255.255.255
  Address determined by setup command
  MTU is 1500 bytes
  Helper address is not set
  Directed broadcast forwarding is disabled
  Outgoing access list is not set
  Inbound  access list is S2_ADMIN
  ...
```

