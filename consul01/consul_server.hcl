datacenter = "dc1"
data_dir   = "/opt/consul"

server = true
bootstrap_expect = 1

bind_addr      = "{{ GetInterfaceIP \"eth1\" }}"
advertise_addr = "{{ GetInterfaceIP \"eth1\" }}"

client_addr = "0.0.0.0"

ui_config {
  enabled = true
}

connect {
  enabled = true
}

ports {
  grpc = 8502
}
