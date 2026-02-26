server = false
datacenter = "dc1"
data_dir = "/opt/consul"

bind_addr      = "{{ GetInterfaceIP \"eth1\" }}"
advertise_addr = "{{ GetInterfaceIP \"eth1\" }}"

# ВАЖНО: чтобы работал curl на 127.0.0.1 и gRPC тоже был доступен локально
client_addr = "0.0.0.0"

retry_join = ["192.168.56.10"]   # IP consul_server на host-only сети (проверь свой)

connect {
  enabled = true
}

ports {
  grpc = 8502
}
