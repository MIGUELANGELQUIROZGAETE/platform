# Condiciones sobre el código completo (no solo el nuevo): el laboratorio analiza
# repos existentes y las métricas "new_*" no aplican en el primer análisis.
resource "sonarqube_qualitygate" "lab" {
  name       = "Lab Gate"
  is_default = true

  condition {
    metric    = "vulnerabilities"
    op        = "GT"
    threshold = "0"
  }

  # Calificación: A=1, B=2... GT 1 falla con cualquier nota peor que A
  condition {
    metric    = "security_rating"
    op        = "GT"
    threshold = "1"
  }

  condition {
    metric    = "duplicated_lines_density"
    op        = "GT"
    threshold = "3"
  }

  condition {
    metric    = "coverage"
    op        = "LT"
    threshold = "70"
  }
}
