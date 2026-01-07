job [[ template "job_name" . ]] {
  [[ template "region" . ]]
  datacenters = [[ var "datacenters" . | toStringList ]]
  type        = "service"

  update {
    max_parallel     = 1
    min_healthy_time = "30s"
    healthy_deadline = "5m"
    auto_revert      = true
  }

  group "garage" {
    count = [[ var "count" . ]]

    restart {
      attempts = 10
      interval = "5m"
      delay    = "15s"
      mode     = "delay"
    }

    network {
      mode = "bridge"

      port "rpc" {
        to = 3901
      }

      port "s3" {
        to = 3900
      }

      port "web" {
        to = 3902
      }

      port "admin" {
        to = 3903
      }
    }

    [[ if var "register_service" . ]]
    service {
      name     = "[[ var "service_name" . ]]-rpc"
      port     = "rpc"
      provider = "nomad"

      check {
        type     = "tcp"
        interval = "10s"
        timeout  = "2s"
      }
    }

    service {
      name     = "[[ var "service_name" . ]]-s3"
      port     = "s3"
      provider = "nomad"
      tags     = [[ var "service_tags" . | toStringList ]]

      check {
        type     = "http"
        path     = "/health"
        interval = "10s"
        timeout  = "2s"
      }
    }

    service {
      name     = "[[ var "service_name" . ]]-web"
      port     = "web"
      provider = "nomad"

      check {
        type     = "tcp"
        interval = "10s"
        timeout  = "2s"
      }
    }

    service {
      name     = "[[ var "service_name" . ]]-admin"
      port     = "admin"
      provider = "nomad"

      check {
        type     = "http"
        path     = "/health"
        interval = "10s"
        timeout  = "2s"
      }
    }
    [[ end ]]

    volume "garage-data" {
      type      = "host"
      source    = "garage-data"
      read_only = false
    }

    volume "garage-meta" {
      type      = "host"
      source    = "garage-meta"
      read_only = false
    }

    task "garage" {
      driver = "docker"

      config {
        image = "dxflrs/garage:[[ var "garage_version" . ]]"
        ports = ["rpc", "s3", "web", "admin"]
      }

      volume_mount {
        volume      = "garage-data"
        destination = "/var/lib/garage/data"
        read_only   = false
      }

      volume_mount {
        volume      = "garage-meta"
        destination = "/var/lib/garage/meta"
        read_only   = false
      }

      env {
        RUST_LOG = "info"
      }

      template {
        data = <<-EOF
metadata_dir = "/var/lib/garage/meta"
data_dir = "/var/lib/garage/data"
db_engine = "[[ var "db_engine" . ]]"

replication_factor = [[ var "replication_factor" . ]]

[rpc]
secret = "[[ var "rpc_secret" . ]]"
bind_addr = "[::]:3901"
rpc_public_addr = "{{ env "NOMAD_HOST_ADDR_rpc" }}"
bootstrap_peers = [
{{- range $i, $svc := nomadService "[[ var "service_name" . ]]-rpc" }}
  {{- if ne $i 0 }},{{ end }}
  "{{ .Address }}:{{ .Port }}"
{{- end }}
]

[s3_api]
s3_region = "garage"
api_bind_addr = "[::]:3900"
root_domain = ".s3.garage.localhost"

[s3_web]
bind_addr = "[::]:3902"
root_domain = ".web.garage.localhost"

[admin]
api_bind_addr = "[::]:3903"
[[ if var "admin_token" . -]]
admin_token = "[[ var "admin_token" . ]]"
[[- end ]]
EOF
        destination = "local/garage.toml"
        change_mode = "restart"
      }

      resources {
        cpu    = [[ var "cpu" . ]]
        memory = [[ var "memory" . ]]
      }
    }

    task "peer-connect" {
      driver = "docker"

      lifecycle {
        hook    = "poststart"
        sidecar = false
      }

      config {
        image   = "dxflrs/garage:[[ var "garage_version" . ]]"
        command = "/bin/sh"
        args    = ["-c", "/local/connect-peers.sh"]
      }

      volume_mount {
        volume      = "garage-meta"
        destination = "/var/lib/garage/meta"
        read_only   = true
      }

      template {
        data = <<-EOF
metadata_dir = "/var/lib/garage/meta"
data_dir = "/var/lib/garage/data"
db_engine = "[[ var "db_engine" . ]]"
replication_factor = [[ var "replication_factor" . ]]

[rpc]
secret = "[[ var "rpc_secret" . ]]"
bind_addr = "[::]:3901"
rpc_public_addr = "{{ env "NOMAD_HOST_ADDR_rpc" }}"

[s3_api]
s3_region = "garage"
api_bind_addr = "[::]:3900"

[admin]
api_bind_addr = "[::]:3903"
EOF
        destination = "local/garage.toml"
      }

      template {
        data = <<-EOF
#!/bin/sh
set -e

echo "Waiting for Garage to start..."
sleep 10

echo "Discovering peers via Nomad service discovery..."
{{- range nomadService "[[ var "service_name" . ]]-rpc" }}
echo "Connecting to {{ .Address }}:{{ .Port }}"
garage node connect {{ .Address }}:{{ .Port }} || true
{{- end }}

echo "Cluster status:"
garage status || true
EOF
        destination = "local/connect-peers.sh"
        perms       = "0755"
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }
  }
}
