terraform {
  required_version = "~> 1.13"

  required_providers {
    sonarqube = {
      source  = "jdamata/sonarqube"
      version = "0.16.31"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }

  # El estado y los planes guardan atributos sensibles: se cifran siempre (enforced
  # impide leer o escribir uno sin cifrar). La clave se deriva de la frase de paso.
  encryption {
    key_provider "pbkdf2" "lab" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "lab" {
      keys = key_provider.pbkdf2.lab
    }

    state {
      method   = method.aes_gcm.lab
      enforced = true
    }

    plan {
      method   = method.aes_gcm.lab
      enforced = true
    }
  }
}

variable "state_passphrase" {
  type        = string
  sensitive   = true
  description = "Frase de paso que cifra el estado y los planes (mínimo 16 caracteres). Se entrega con TF_VAR_state_passphrase."

  validation {
    condition     = length(var.state_passphrase) >= 16
    error_message = "La frase de paso debe tener al menos 16 caracteres."
  }
}

# host, user y pass se leen de SONARQUBE_HOST, SONARQUBE_USER y SONARQUBE_PASS.
provider "sonarqube" {}
