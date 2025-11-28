# This code is compatible with Terraform 4.25.0 and versions that are backwards compatible to 4.25.0.
# For information about validating this Terraform code, see https://developer.hashicorp.com/terraform/tutorials/gcp-get-started/google-cloud-platform-build#format-and-validate-the-configuration
terraform {
    required_version = ">= 1.5.7"
    required_providers {
        google = {
            source  = "google"
            #version = "1.1.1"
            # Loops when invoking modules don't work well under this version
            # constraints = ">= 1.1.1"
        }
    }
}

provider google {
  project     = "lpiot-sandbox-001"
  region      = "us-central1"
}

resource "google_compute_instance" "bastion" {
  count = 0
  boot_disk {
    auto_delete = true
    device_name = "instance-20251127-165443"

    initialize_params {
      image = "projects/debian-cloud/global/images/debian-12-bookworm-v20251111"
      size  = 10
      type  = "pd-balanced"
    }

    mode = "READ_WRITE"
  }

  can_ip_forward      = false
  deletion_protection = false
  enable_display      = false

  labels = {
    goog-ec-src           = "vm_add-tf"
    goog-ops-agent-policy = "v2-x86-template-1-4-0"
  }

  machine_type = "e2-medium"

  metadata = {
    enable-osconfig = "TRUE"
    ssh-keys        = "ludovic:ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE5RV9HmAi2+zlB2wrTDTTFokNgfj/kqqPhhStPX4L/A ludovic@lpiot-loliqueru.local"
  }

  name = "bastion"

  network_interface {
    access_config {
      network_tier = "PREMIUM"
    }

    queue_count = 0
    stack_type  = "IPV4_ONLY"
    subnetwork  = "projects/lpiot-sandbox-001/regions/us-central1/subnetworks/default"
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
    preemptible         = false
    provisioning_model  = "STANDARD"
  }

  service_account {
    email  = "891260853413-compute@developer.gserviceaccount.com"
    scopes = ["https://www.googleapis.com/auth/devstorage.read_only", "https://www.googleapis.com/auth/logging.write", "https://www.googleapis.com/auth/monitoring.write", "https://www.googleapis.com/auth/service.management.readonly", "https://www.googleapis.com/auth/servicecontrol", "https://www.googleapis.com/auth/trace.append"]
  }

  shielded_instance_config {
    enable_integrity_monitoring = true
    enable_secure_boot          = false
    enable_vtpm                 = true
  }

  zone = "us-central1-c"
}

resource "google_compute_instance" "demo" {
  count = 22
  boot_disk {
    auto_delete = true
    device_name = "instance-20251127-165443"

    initialize_params {
      image = "projects/debian-cloud/global/images/debian-12-bookworm-v20251111"
      size  = 10
      type  = "pd-balanced"
    }

    mode = "READ_WRITE"
  }

  can_ip_forward      = false
  deletion_protection = false
  enable_display      = false

  labels = {
    goog-ec-src           = "vm_add-tf"
    goog-ops-agent-policy = "v2-x86-template-1-4-0"
  }

  machine_type = "e2-medium"

  metadata = {
    enable-osconfig = "TRUE"
    ssh-keys        = "ludovic:ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE5RV9HmAi2+zlB2wrTDTTFokNgfj/kqqPhhStPX4L/A ludovic@lpiot-loliqueru.local"
  }

  name = "demo${count.index}"

  network_interface {
    access_config {
      network_tier = "PREMIUM"
    }

    queue_count = 0
    stack_type  = "IPV4_ONLY"
    subnetwork  = "projects/lpiot-sandbox-001/regions/us-central1/subnetworks/default"
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
    preemptible         = false
    provisioning_model  = "STANDARD"
  }

  service_account {
    email  = "891260853413-compute@developer.gserviceaccount.com"
    scopes = ["https://www.googleapis.com/auth/devstorage.read_only", "https://www.googleapis.com/auth/logging.write", "https://www.googleapis.com/auth/monitoring.write", "https://www.googleapis.com/auth/service.management.readonly", "https://www.googleapis.com/auth/servicecontrol", "https://www.googleapis.com/auth/trace.append"]
  }

  shielded_instance_config {
    enable_integrity_monitoring = true
    enable_secure_boot          = false
    enable_vtpm                 = true
  }

  zone = "us-central1-c"
}

locals {
  instance_ips = { for k,v in google_compute_instance.demo: k => v.network_interface[0].access_config[0].nat_ip }
}
output "instance_ip" {
  value = local.instance_ips
}

# module "ops_agent_policy" {
#   source          = "github.com/terraform-google-modules/terraform-google-cloud-operations/modules/ops-agent-policy"
#   project         = "lpiot-sandbox-001"
#   zone            = "us-central1-c"
#   assignment_id   = "goog-ops-agent-v2-x86-template-1-4-0-us-central1-c"
#   agents_rule = {
#     package_state = "installed"
#     version = "latest"
#   }
#   instance_filter = {
#     all = false
#     inclusion_labels = [{
#       labels = {
#         goog-ops-agent-policy = "v2-x86-template-1-4-0"
#       }
#     }]
#   }
# }