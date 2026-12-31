# Merged on top of `nomad agent -dev`. Non-default ports, and this lab's Consul only.
name = "canary-lab"

ports {
  http = 14646
  rpc  = 14647
  serf = 14648
}

consul {
  address = "127.0.0.1:18500"
}

# By default Nomad removes Nomad-labelled containers it does not recognise.
# Off here, so this agent never deletes another Nomad's containers.
plugin "docker" {
  config {
    gc {
      image = false # keep old images, so a rollback never needs to pull again
      dangling_containers {
        enabled = false
      }
    }
  }
}
