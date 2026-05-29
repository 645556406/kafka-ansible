#!/bin/bash

set -e

print_usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  -z, --zookeeper <ip1,ip2,ip3>   Zookeeper节点IP地址，逗号分隔（至少1个，建议3个）"
    echo "  -k, --kafka <ip1,ip2,ip3>       Kafka节点IP地址，逗号分隔（至少1个，建议3个）"
    echo "  -u, --user <username>           SSH用户名（默认：root）"
    echo "  -h, --help                      显示帮助信息"
    echo ""
    echo "Examples:"
    echo "  $0 -z 192.168.1.101,192.168.1.102,192.168.1.103 -k 192.168.1.201,192.168.1.202,192.168.1.203"
    echo "  $0 -z 192.168.1.101 -k 192.168.1.201 -u admin"
}

ZOOKEEPER_IPS=""
KAFKA_IPS=""
ANSIBLE_USER="root"

while [[ $# -gt 0 ]]; do
    case "$1" in
        -z|--zookeeper)
            ZOOKEEPER_IPS="$2"
            shift 2
            ;;
        -k|--kafka)
            KAFKA_IPS="$2"
            shift 2
            ;;
        -u|--user)
            ANSIBLE_USER="$2"
            shift 2
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

if [[ -z "$ZOOKEEPER_IPS" ]]; then
    echo "Error: Zookeeper IPs are required"
    print_usage
    exit 1
fi

if [[ -z "$KAFKA_IPS" ]]; then
    echo "Error: Kafka IPs are required"
    print_usage
    exit 1
fi

IFS=',' read -ra ZK_ARRAY <<< "$ZOOKEEPER_IPS"
IFS=',' read -ra KAFKA_ARRAY <<< "$KAFKA_IPS"

INVENTORY_FILE="/tmp/kafka_inventory_$(date +%Y%m%d_%H%M%S).ini"

cat > "$INVENTORY_FILE" << EOF
[zookeeper]
EOF

for i in "${!ZK_ARRAY[@]}"; do
    idx=$((i + 1))
    echo "zk${idx} ansible_host=${ZK_ARRAY[i]} zookeeper_id=${idx}" >> "$INVENTORY_FILE"
done

cat >> "$INVENTORY_FILE" << EOF

[kafka]
EOF

for i in "${!KAFKA_ARRAY[@]}"; do
    idx=$((i + 1))
    echo "kafka${idx} ansible_host=${KAFKA_ARRAY[i]} kafka_broker_id=${idx}" >> "$INVENTORY_FILE"
done

cat >> "$INVENTORY_FILE" << EOF

[all:vars]
ansible_user=${ANSIBLE_USER}
EOF

echo "Generated inventory file: $INVENTORY_FILE"
echo "Contents:"
cat "$INVENTORY_FILE"
echo ""

read -p "Press Enter to start deployment (Ctrl+C to cancel)..."

ansible-playbook -i "$INVENTORY_FILE" kafka-cluster.yml

rm -f "$INVENTORY_FILE"
echo "Deployment completed. Temporary inventory file removed."