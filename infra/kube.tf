locals {
  name = "geoservers"
  version = "1.32"
  user = "admin"
  ssh_key_path = "~/.ssh/id_rsa.pub"
}

module "kube" {
  source = "github.com/terraform-yc-modules/terraform-yc-kubernetes"
  cluster_name = local.name
  cluster_version = local.version
  release_channel = "REGULAR"

  network_id = yandex_vpc_network.this.id

  master_locations = [
    {
      zone = yandex_vpc_subnet.this.zone
      subnet_id = yandex_vpc_subnet.this.id
    }
  ]
  master_auto_upgrade = false

  # custom_metadata = {
  #   user-data = templatefile("cloud-init.yaml.tftpl", {
  #     user = local.user
  #     ssh_public_key = file(local.ssh_key_path)
  #   })   
  # }
  enable_oslogin_or_ssh_keys = {
    enable-oslogin = "true"
    # ssh-keys = "${local.user}:${file(local.ssh_key_path)}"
    ssh-keys = null
  }

  node_groups = {
    "yc-k8s-ng-01" = {
      description = "Kubernetes nodes group 01"
      fixed_scale = {
        size = 1
      }

      node_labels = {
        role = "worker-01"
        environment = "testing"
      }

      nat = true

      node_cores = 2
      node_memory = 4
      core_fraction = 5
      
      platform_id = "standard-v1"


      preemptible = true

      
    },
  }
}

resource "terraform_data" "get_kubeconfig" {
  provisioner "local-exec" {
    command = "yc managed-kubernetes cluster get-credentials --id ${module.kube.cluster_id} --external --force"
  }

  depends_on = [module.kube]
}