locals {
  # Region code: area, then cardinal point (euw = Europe West).
  region_codes = {
    westeurope         = "euw"
    northeurope        = "eun"
    francecentral      = "frc"
    francesouth        = "frs"
    germanywestcentral = "gwc"
    germanynorth       = "gn"
    belgiumcentral     = "bec"
    netherlandscentral = "nlc"
    swedencentral      = "sec"
    norwayeast         = "noe"
    norwaywest         = "now"
    switzerlandnorth   = "chn"
    switzerlandwest    = "chw"
    italynorth         = "itn"
    spaincentral       = "esc"
    polandcentral      = "plc"
    uksouth            = "uks"
    ukwest             = "ukw"
    eastus             = "use"
    eastus2            = "use2"
    westus             = "usw"
    westus2            = "usw2"
    westus3            = "usw3"
    centralus          = "usc"
    northcentralus     = "usnc"
    southcentralus     = "ussc"
    canadacentral      = "cac"
    canadaeast         = "cae"
  }

  # Unknown regions get a placeholder so the other names stay valid; the region_code output reports the error.
  location = lower(replace(var.location, " ", ""))
  region   = lookup(local.region_codes, local.location, "xxx")
  base     = "${var.workload}-${var.environment}-${local.region}-${var.instance}"

  # <abbr>-<workload>-<env>-<region>-<instance>, abbreviations from the Microsoft Cloud Adoption Framework.
  standard = {
    for abbr in [
      "rg", "vnet", "snet", "nsg", "rt", "peer", "afw", "afwp", "pip", "vgw", "pe", "sqldb",
      "asp", "vm", "nic", "osdisk", "log", "appi", "ampls", "ag", "budget",
    ] : abbr => "${abbr}-${local.base}"
  }

  # Globally unique names (public DNS) get the optional suffix.
  dash_suffix = var.suffix == null ? "" : "-${var.suffix}"
  unique = {
    for abbr in ["app", "sql", "psql"] : abbr => "${abbr}-${local.base}${local.dash_suffix}"
  }

  # Key Vault: 3 to 24 characters. Only the workload is cut, so env, region and instance stay readable.
  kv_tail = "-${var.environment}-${local.region}-${var.instance}${local.dash_suffix}"
  kv      = "kv-${substr(var.workload, 0, 24 - 3 - length(local.kv_tail))}${local.kv_tail}"

  # Storage: 3 to 24 lowercase letters and digits, no hyphen.
  st_tail = "${var.environment}${local.region}${var.instance}${var.suffix == null ? "" : var.suffix}"
  st      = "st${substr(var.workload, 0, 24 - 2 - length(local.st_tail))}${local.st_tail}"

  # Registry: 5 to 50 letters and digits, no hyphen. The longest inputs give 27 characters.
  cr = "cr${var.workload}${local.st_tail}"

  # Windows computer names are limited to 15 characters.
  vm_windows_tail = "${var.environment}${local.region}${var.instance}"
  vm_windows      = "vm${substr(var.workload, 0, 15 - 2 - length(local.vm_windows_tail))}${local.vm_windows_tail}"

  names = merge(local.standard, local.unique, {
    kv         = local.kv
    st         = local.st
    cr         = local.cr
    vm_windows = local.vm_windows
  })
}
