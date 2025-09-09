locals {
  vpc_network_name = "default"
  vpc_network_zone = "ru-central1-a"
  vpc_subnet_name = "default"

  # kube_sa_name = "kube-sa-${data.yandex_resourcemanager_folder.this.name}"
  # kube_sa_roles = ["k8s.clusters.agent", "vpc.publicAdmin", "container-registry.images.puller"]
}

data "yandex_resourcemanager_folder" "this" {
  cloud_id    = var.cloud_id
  folder_id   = var.folder_id
}

resource "yandex_vpc_network" "this" {
  name = local.vpc_network_name
}

resource "yandex_vpc_subnet" "this" {
  name           = local.vpc_subnet_name
  v4_cidr_blocks = ["192.168.10.0/24"]
  network_id     = yandex_vpc_network.this.id
}


# resource "yandex_iam_service_account" "kube" {
#   name = local.kube_sa_name
# }

# # Назначение роли сервисному аккаунту
# resource "yandex_resourcemanager_folder_iam_member" "storage_editor" {
#   for_each = toset(local.kube_sa_roles)
#   folder_id = var.folder_id
#   role      = each.key
#   member    = "serviceAccount:${yandex_iam_service_account.kube.id}"
# }



# module "kube" {

# }