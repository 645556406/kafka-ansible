# Kafka集群部署Ansible剧本

本项目提供了用于在 Rocky Linux 8.10 系统上部署 Kafka 集群的 Ansible 剧本。

## 项目结构

```
kafka-ansible/
├── kafka-cluster.yml          # 主剧本文件
├── inventory.ini              # 示例inventory文件
├── group_vars/
│   └── all.yml                # 全局变量配置
└── roles/
    ├── zookeeper/             # Zookeeper角色
    └── kafka/                 # Kafka角色
```

## 主要功能

1. **系统准备**：禁用 firewalld、设置 SELinux 为 permissive 模式
2. **Zookeeper 部署**：安装配置 Zookeeper 3.9.2 集群
3. **Kafka 部署**：安装配置 Kafka 3.7.1 集群
4. **集群验证**：创建测试 topic 并验证集群状态

## 环境要求

- 目标系统：Rocky Linux 8.10
- Ansible 版本：2.10+
- Python 版本：3.6+

## 使用方法

### 1. 配置 inventory 文件

编辑 `inventory.ini`，配置目标主机：

```ini
[zookeeper]
zk1.example.com zookeeper_id=1
zk2.example.com zookeeper_id=2
zk3.example.com zookeeper_id=3

[kafka]
kafka1.example.com kafka_broker_id=1
kafka2.example.com kafka_broker_id=2
kafka3.example.com kafka_broker_id=3

[all:vars]
ansible_user=root
```

### 2. 执行剧本

```bash
ansible-playbook -i inventory.ini kafka-cluster.yml
```

## 变量配置

主要配置项位于 `group_vars/all.yml`：

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| kafka_version | 3.7.1 | Kafka 版本 |
| zookeeper_version | 3.9.2 | Zookeeper 版本 |
| kafka_user | kafka | Kafka 运行用户 |
| kafka_home | /opt/kafka | Kafka 安装目录 |
| kafka_data_dir | /data/kafka | Kafka 数据目录 |
| zookeeper_user | zookeeper | Zookeeper 运行用户 |
| zookeeper_home | /opt/zookeeper | Zookeeper 安装目录 |
| zookeeper_data_dir | /data/zookeeper | Zookeeper 数据目录 |

## 角色说明

### zookeeper 角色

- 安装 Java 11 依赖
- 创建专用用户和目录
- 下载并解压 Zookeeper
- 配置集群（自动生成 myid 和 zoo.cfg）
- 配置 systemd 服务

### kafka 角色

- 安装 Java 11 依赖
- 创建专用用户和目录
- 下载并解压 Kafka
- 配置 broker（自动生成 server.properties）
- 配置 systemd 服务

## 集群验证

剧本执行完成后会自动：
1. 等待 Kafka 服务启动
2. 创建测试 topic `test-topic`（3分区，3副本）
3. 列出所有 topic 验证集群状态# kafka-ansible
