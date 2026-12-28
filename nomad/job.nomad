job "demo-food-truck" {
  datacenters = ["dc1"]
  type        = "service"

  group "app" {
   
    count = 2 

   
    update {
      max_parallel     = 1      # Only update 1 instance at a time
      min_healthy_time = "10s"  # Must stay healthy for 10 seconds before moving on
      healthy_deadline = "2m"   # If it's not healthy in 2 mins, give up and rollback
      canary           = 1      # 1 instance is the canary (taste tester)
      auto_revert      = true   # If the canary fails, automatically go back to the old version!
    }

    network {
      port "http" {
        to = 8080 # Map the container's 8080 port
      }
    }

    
    service {
      name = "demo-food-truck"
      port = "http"

      check {
        name     = "alive"
        type     = "http"
        path     = "/health" # This is the endpoint we built in Week 1!
        interval = "5s"      # Check every 5 seconds
        timeout  = "2s"      # If it takes longer than 2s, it's dead
      }
    }

    task "server" {
      driver = "docker"

      config {
        
        image = "ghcr.io/robeerah/demo-food-truck:latest" 
        ports = ["http"]
      }

      resources {
        cpu    = 100
        memory = 128
      }
    }
  }
}